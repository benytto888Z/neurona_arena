<?php

namespace App\Services;

use App\Models\Answer;
use App\Models\Category;
use App\Models\Question;
use App\Models\Quiz;
use App\Models\SubCategory;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class DeepSeekService
{
    private string $apiKey;
    private string $apiUrl;
    private string $model;
    private int $maxTokens;
    private float $temperature;
    private int $timeout;

    public function __construct()
    {
        $this->apiKey = config('deepseek.api_key', '');
        $this->apiUrl = config('deepseek.api_url', 'https://api.deepseek.com/chat/completions');
        $this->model = config('deepseek.model', 'deepseek-chat');
        $this->maxTokens = (int) config('deepseek.max_tokens', 4096);
        $this->temperature = (float) config('deepseek.temperature', 0.7);
        $this->timeout = (int) config('deepseek.timeout', 360);
    }

    /**
     * Générer un quiz complet round par round
     */
    public function generateFullQuiz(
        int     $userId,
        string  $gameMode,
        ?int    $categoryId = null,
        ?int    $subcategoryId = null,
        string  $language = 'fr',
        string  $difficulty = 'moyen',
        ?string $customTopic = null
    ): array {
        if (empty($this->apiKey)) {
            throw new \Exception('DEEPSEEK_API_KEY manquante dans .env');
        }

        // Déterminer le thème
        $categoryName = 'Culture Générale';
        $subcategoryName = null;

        if ($categoryId) {
            $category = Category::find($categoryId);
            if ($category) $categoryName = $category->name;
        }
        if ($subcategoryId) {
            $subcategory = SubCategory::find($subcategoryId);
            if ($subcategory) $subcategoryName = $subcategory->name;
        }

        $topic = $customTopic ?? ($subcategoryName
            ? "{$categoryName} - {$subcategoryName}"
            : $categoryName);

        $questionsConfig = config("deepseek.questions_per_round.{$gameMode}", [1 => 9, 2 => 8, 3 => 6, 4 => 5]);
        $totalQuestions = array_sum($questionsConfig);

        Log::info('DeepSeek: Début génération quiz', [
            'topic' => $topic,
            'mode' => $gameMode,
            'total' => $totalQuestions,
        ]);

        // Créer le quiz vide
        DB::beginTransaction();
        try {
            $quiz = Quiz::create([
                'title' => "Quiz {$topic}",
                'description' => "Généré automatiquement par IA sur le thème : {$topic}",
                'user_id' => $userId,
                'category_id' => $categoryId,
                'subcategory_id' => $subcategoryId,
                'language' => $language,
                'source' => 'deepseek',
                'status' => 'draft',
                'difficulty' => $difficulty,
                'game_mode' => $gameMode,
                'is_public' => false,
                'deepseek_prompt' => "Topic: {$topic}, Mode: {$gameMode}",
            ]);
            DB::commit();
        } catch (\Exception $e) {
            DB::rollBack();
            throw new \Exception('Erreur création quiz : ' . $e->getMessage());
        }

        // Générer round par round
        $totalGenerated = 0;
        $errors = [];

        foreach ($questionsConfig as $round => $count) {
            $roundName = config("deepseek.round_names.{$round}", "Round {$round}");
            $roundDiff = config("deepseek.round_difficulty.{$round}", 'moyen');

            Log::info("DeepSeek: Génération Round {$round}", [
                'name' => $roundName,
                'count' => $count,
            ]);

            try {
                $prompt = $this->buildRoundPrompt($topic, $round, $roundName, $count, $roundDiff, $language);
                $rawResponse = $this->callApi($prompt);
                $questionsData = $this->parseResponse($rawResponse);

                $saved = $this->saveRoundQuestions($quiz, $round, $questionsData, $count);
                $totalGenerated += $saved;

                Log::info("DeepSeek: Round {$round} OK", ['saved' => $saved]);
            } catch (\Exception $e) {
                $errors[] = "Round {$round}: " . $e->getMessage();
                Log::error("DeepSeek: Erreur Round {$round}", ['error' => $e->getMessage()]);
                continue;
            }
        }

        if ($totalGenerated === 0) {
            $quiz->delete();
            throw new \Exception("Aucune question générée. Erreurs : " . implode(' | ', $errors));
        }

        $quiz->refresh();
        $quiz->load(['category', 'subcategory', 'questions.answers']);

        return [
            'quiz' => $quiz,
            'quiz_id' => $quiz->quiz_id,
            'total_questions' => $totalGenerated,
            'rounds' => $questionsConfig,
            'errors' => $errors,
        ];
    }

    /**
     * Générer un seul round
     */
    public function generateSingleRound(Quiz $quiz, int $roundNumber, int $count, string $difficulty = 'moyen'): array
    {
        if (empty($this->apiKey)) {
            throw new \Exception('DEEPSEEK_API_KEY manquante dans .env');
        }

        $topic = $quiz->subcategory
            ? ($quiz->category?->name ?? 'Culture Générale') . ' - ' . $quiz->subcategory->name
            : ($quiz->category?->name ?? 'Culture Générale');

        $roundName = config("deepseek.round_names.{$roundNumber}", "Round {$roundNumber}");
        $roundDiff = config("deepseek.round_difficulty.{$roundNumber}", 'moyen');

        $prompt = $this->buildRoundPrompt($topic, $roundNumber, $roundName, $count, $roundDiff, $quiz->language);
        $rawResponse = $this->callApi($prompt);
        $questionsData = $this->parseResponse($rawResponse);

        $savedQuestions = [];
        $currentMax = Question::where('quiz_id', $quiz->id)
            ->where('round_number', $roundNumber)
            ->max('question_order') ?? 0;

        $timer = match ($roundNumber) {
            1 => 15,
            2 => 8,
            3 => 12,
            4 => 15,
            default => 15,
        };

        DB::beginTransaction();
        try {
            foreach ($questionsData as $index => $qData) {
                if ($index >= $count) break;
                if (empty($qData['text'])) continue;

                $currentMax++;

                $question = Question::create([
                    'quiz_id' => $quiz->id,
                    'round_number' => $roundNumber,
                    'question_order' => $currentMax,
                    'question_text' => trim($qData['text']),
                    'media_type' => 'none',
                    'media_url' => null,
                    'difficulty' => $this->normalizeDifficulty($qData['difficulty'] ?? 'moyen'),
                    'timer_seconds' => $timer,
                    'explanation' => trim($qData['explanation'] ?? ''),
                ]);

                $this->createAnswers($question, $qData['answers'] ?? []);
                $savedQuestions[] = $question->fresh('answers');
            }
            DB::commit();
        } catch (\Exception $e) {
            DB::rollBack();
            throw $e;
        }

        return [
            'round' => $roundNumber,
            'count' => count($savedQuestions),
            'questions' => $savedQuestions,
        ];
    }

    /**
     * Construire le prompt pour un round
     */
    private function buildRoundPrompt(string $topic, int $round, string $roundName, int $count, string $difficulty, string $language): string
    {
        $langName = match ($language) {
            'fr' => 'français',
            'en' => 'anglais',
            'es' => 'espagnol',
            'de' => 'allemand',
            default => 'français',
        };

        $difficultyFr = match ($difficulty) {
            'facile', 'easy' => 'facile',
            'difficile', 'hard' => 'difficile',
            default => 'moyen',
        };

        return <<<PROMPT
Génère exactement {$count} questions QCM en {$langName} sur le thème "{$topic}".
Round {$round}: "{$roundName}", niveau {$difficultyFr}.

Règles IMPORTANTES :
- Chaque question a 4 réponses (A, B, C, D)
- Exactement 1 bonne réponse par question
- Les mauvaises réponses doivent être crédibles
- Questions variées et intéressantes

Format de réponse UNIQUEMENT JSON (sans texte avant ou après) :
{
  "questions": [
    {
      "text": "Question ?",
      "difficulty": "moyen",
      "explanation": "Petite explication de la réponse",
      "answers": [
        {"letter": "A", "text": "Réponse A", "is_correct": false},
        {"letter": "B", "text": "Réponse B", "is_correct": true},
        {"letter": "C", "text": "Réponse C", "is_correct": false},
        {"letter": "D", "text": "Réponse D", "is_correct": false}
      ]
    }
  ]
}

Ne réponds que par ce JSON, sans aucun autre texte.
PROMPT;
    }

    /**
     * Appel API DeepSeek
     */
    private function callApi(string $prompt): string
    {
        Log::info('DeepSeek API Call', ['url' => $this->apiUrl]);

        try {
            $response = Http::timeout($this->timeout)
                ->connectTimeout(30)
                ->withHeaders([
                    'Authorization' => 'Bearer ' . $this->apiKey,
                    'Content-Type' => 'application/json',
                ])
                ->post($this->apiUrl, [
                    'model' => $this->model,
                    'messages' => [
                        [
                            'role' => 'system',
                            'content' => 'Tu es un générateur de quiz. Réponds UNIQUEMENT en JSON valide.',
                        ],
                        [
                            'role' => 'user',
                            'content' => $prompt,
                        ],
                    ],
                    'max_tokens' => $this->maxTokens,
                    'temperature' => $this->temperature,
                ]);

            if ($response->successful()) {
                $data = $response->json();
                if (isset($data['choices'][0]['message']['content'])) {
                    return $data['choices'][0]['message']['content'];
                }
                throw new \Exception('Format réponse invalide');
            }

            throw new \Exception('HTTP ' . $response->status() . ': ' . substr($response->body(), 0, 200));

        } catch (\Exception $e) {
            Log::error('DeepSeek API Error', ['error' => $e->getMessage()]);
            throw new \Exception('Erreur API DeepSeek : ' . $e->getMessage());
        }
    }

    /**
     * Parser la réponse JSON
     */
    private function parseResponse(string $rawContent): array
    {
        $content = trim($rawContent);

        // Nettoyer le markdown
        $content = preg_replace('/^```json\s*/i', '', $content);
        $content = preg_replace('/^```\s*/i', '', $content);
        $content = preg_replace('/\s*```$/i', '', $content);
        $content = trim($content);

        // Parser JSON
        $decoded = json_decode($content, true);

        if (json_last_error() === JSON_ERROR_NONE) {
            if (isset($decoded['questions'])) {
                return $decoded['questions'];
            }
            if (isset($decoded[0]['text'])) {
                return $decoded;
            }
        }

        // Extraire le JSON du texte
        if (preg_match('/\{[\s\S]*"questions"[\s\S]*\}/', $content, $matches)) {
            $decoded = json_decode($matches[0], true);
            if (isset($decoded['questions'])) {
                return $decoded['questions'];
            }
        }

        Log::error('DeepSeek Parse Error', ['content' => substr($content, 0, 500)]);
        throw new \Exception('Impossible de parser la réponse DeepSeek');
    }

    /**
     * Sauvegarder les questions d'un round
     */
    private function saveRoundQuestions(Quiz $quiz, int $round, array $questionsData, int $maxCount): int
    {
        $saved = 0;
        $orderStart = Question::where('quiz_id', $quiz->id)
            ->where('round_number', $round)
            ->max('question_order') ?? 0;

        $timer = match ($round) {
            1 => 15,
            2 => 8,
            3 => 12,
            4 => 15,
            default => 15,
        };

        DB::beginTransaction();
        try {
            foreach ($questionsData as $index => $qData) {
                if ($index >= $maxCount) break;
                if (empty($qData['text'])) {
                    Log::warning('DeepSeek: Question sans texte ignorée', ['data' => $qData]);
                    continue;
                }

                $orderStart++;

                // Créer la question
                $question = Question::create([
                    'quiz_id' => $quiz->id,
                    'round_number' => $round,
                    'question_order' => $orderStart,
                    'question_text' => trim($qData['text']),
                    'media_type' => 'none',
                    'media_url' => null,
                    'difficulty' => $this->normalizeDifficulty($qData['difficulty'] ?? 'moyen'),
                    'timer_seconds' => $timer,
                    'explanation' => trim($qData['explanation'] ?? ''),
                ]);

                // Vérifier et préparer les réponses
                $answersData = $qData['answers'] ?? [];

                if (empty($answersData)) {
                    Log::warning('DeepSeek: Pas de réponses pour la question, utilisation fallback', [
                        'question_id' => $question->id,
                    ]);
                    $answersData = $this->getDefaultAnswers();
                }

                // Nettoyer les réponses au format attendu par storeAll
                $formattedAnswers = $this->formatAnswersForStoreAll($answersData);

                // Utiliser la même logique que storeAll
                $this->saveAnswersForQuestion($question, $formattedAnswers);

                $saved++;

                Log::info('DeepSeek: Question et réponses sauvegardées', [
                    'question_id' => $question->id,
                    'answers_count' => $question->answers()->count(),
                ]);
            }
            DB::commit();
            return $saved;
        } catch (\Exception $e) {
            DB::rollBack();
            Log::error('DeepSeek: Erreur sauvegarde round', [
                'round' => $round,
                'error' => $e->getMessage(),
            ]);
            throw $e;
        }
    }

    /**
     * Formater les réponses pour le storeAll
     */
    private function formatAnswersForStoreAll(array $answersData): array
    {
        $letters = ['A', 'B', 'C', 'D'];
        $formatted = [];

        // Si le tableau est indexé par lettres
        foreach ($answersData as $a) {
            $letter = $a['letter'] ?? $a['Letter'] ?? null;
            $text = $a['text'] ?? $a['Text'] ?? $a['answer_text'] ?? null;
            $isCorrect = $a['is_correct'] ?? $a['isCorrect'] ?? $a['IsCorrect'] ?? false;

            if ($letter && $text) {
                $formatted[$letter] = [
                    'letter' => strtoupper(trim($letter)),
                    'text' => trim($text),
                    'is_correct' => (bool) $isCorrect,
                ];
            }
        }

        // Ajouter les lettres manquantes
        foreach ($letters as $letter) {
            if (!isset($formatted[$letter])) {
                $formatted[$letter] = [
                    'letter' => $letter,
                    'text' => "Réponse " . $letter,
                    'is_correct' => false,
                ];
            }
        }

        // Trier par lettre
        ksort($formatted);

        return array_values($formatted);
    }

    /**
     * Sauvegarder les réponses pour une question (identique à storeAll)
     */
    private function saveAnswersForQuestion(Question $question, array $answers): void
    {
        // Vérifier qu'il y a exactement 1 bonne réponse
        $correctCount = collect($answers)->where('is_correct', true)->count();

        if ($correctCount !== 1) {
            // Auto-correction : mettre la première comme bonne
            Log::warning('DeepSeek: Correction auto - pas exactement 1 bonne réponse', [
                'question_id' => $question->id,
                'correct_count' => $correctCount,
            ]);

            foreach ($answers as $index => $a) {
                $answers[$index]['is_correct'] = ($index === 0);
            }
        }

        // Supprimer les anciennes réponses si existantes
        Answer::where('question_id', $question->id)->delete();

        // Créer les 4 réponses
        foreach ($answers as $answerData) {
            Answer::create([
                'question_id' => $question->id,
                'letter' => $answerData['letter'],
                'answer_text' => trim($answerData['text']),
                'is_correct' => $answerData['is_correct'],
            ]);
        }

        // Vérification finale
        $finalCorrectCount = Answer::where('question_id', $question->id)
            ->where('is_correct', true)
            ->count();

        if ($finalCorrectCount !== 1) {
            Log::error('DeepSeek: Problème final avec les réponses', [
                'question_id' => $question->id,
                'correct_count' => $finalCorrectCount,
            ]);

            // Forcer la correction
            Answer::where('question_id', $question->id)->update(['is_correct' => false]);
            Answer::where('question_id', $question->id)
                ->where('letter', 'A')
                ->update(['is_correct' => true]);
        }
    }


    /**
     * Réponses par défaut (fallback)
     */
    private function getDefaultAnswers(): array
    {
        return [
            ['letter' => 'A', 'text' => 'Option A correcte', 'is_correct' => true],
            ['letter' => 'B', 'text' => 'Option B', 'is_correct' => false],
            ['letter' => 'C', 'text' => 'Option C', 'is_correct' => false],
            ['letter' => 'D', 'text' => 'Option D', 'is_correct' => false],
        ];
    }

    /**
     * Créer les 4 réponses pour une question
     */
    private function createAnswers(Question $question, array $answersData): void
    {
        $letters = ['A', 'B', 'C', 'D'];
        $hasCorrect = false;

        // Nettoyer et valider les réponses
        $validAnswers = [];
        foreach ($answersData as $a) {
            if (!empty($a['letter']) && !empty($a['text'])) {
                $validAnswers[] = [
                    'letter' => strtoupper(trim($a['letter'])),
                    'text' => trim($a['text']),
                    'is_correct' => (bool) ($a['is_correct'] ?? false),
                ];
            }
        }

        // Compléter si moins de 4 réponses
        while (count($validAnswers) < 4) {
            $idx = count($validAnswers);
            $validAnswers[] = [
                'letter' => $letters[$idx],
                'text' => "Réponse " . $letters[$idx],
                'is_correct' => false,
            ];
        }

        // Créer les réponses
        foreach ($validAnswers as $answer) {
            if ($answer['is_correct']) $hasCorrect = true;

            Answer::create([
                'question_id' => $question->id,
                'letter' => $answer['letter'],
                'answer_text' => $answer['text'],
                'is_correct' => $answer['is_correct'],
            ]);
        }

        // Si aucune réponse correcte, mettre A comme correcte
        if (!$hasCorrect) {
            Answer::where('question_id', $question->id)->where('letter', 'A')->update(['is_correct' => true]);
        }

        // Si plusieurs réponses correctes, garder seulement la première
        $correctCount = Answer::where('question_id', $question->id)->where('is_correct', true)->count();
        if ($correctCount > 1) {
            $first = Answer::where('question_id', $question->id)->where('is_correct', true)->orderBy('letter')->first();
            Answer::where('question_id', $question->id)
                ->where('is_correct', true)
                ->where('id', '!=', $first->id)
                ->update(['is_correct' => false]);
        }
    }

    /**
     * Normaliser la difficulté
     */
    private function normalizeDifficulty(string $difficulty): string
    {
        $d = strtolower(trim($difficulty));
        return match ($d) {
            'facile', 'easy' => 'facile',
            'difficile', 'hard' => 'difficile',
            default => 'moyen',
        };
    }

    /**
     * Tester la connexion API
     */
    public function testConnection(): array
    {
        if (empty($this->apiKey)) {
            return ['success' => false, 'message' => 'DEEPSEEK_API_KEY manquante'];
        }

        try {
            $response = Http::timeout(30)
                ->withHeaders(['Authorization' => 'Bearer ' . $this->apiKey])
                ->post($this->apiUrl, [
                    'model' => $this->model,
                    'messages' => [['role' => 'user', 'content' => 'OK']],
                    'max_tokens' => 5,
                ]);

            return [
                'success' => $response->successful(),
                'message' => $response->successful() ? 'Connexion OK' : 'HTTP ' . $response->status(),
            ];
        } catch (\Exception $e) {
            return ['success' => false, 'message' => $e->getMessage()];
        }
    }
}
