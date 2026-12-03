<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Question;
use App\Models\Answer;
use App\Models\Quiz;
use Illuminate\Http\Request;

class QuestionController extends Controller
{
    // Ajouter une question à un quiz existant
    public function store(Request $request, $quizId)
    {
        $quiz = Quiz::findOrFail($quizId);
        $user = $request->user();

        // Vérifie que l'utilisateur peut modifier ce quiz
        if ($user->id !== $quiz->user_id && ! $user->isSuperAdmin()) {
            return response()->json(['message' => 'Action non autorisée.'], 403);
        }

        $validated = $request->validate([
            'text' => 'required|string',
            'type' => 'in:text,image,audio',
            'media_url' => 'nullable|string',
            'sub_category_id' => 'nullable|exists:sub_categories,id',
            'order' => 'integer',
            'answers' => 'required|array|size:4',
            'answers.*.text' => 'required|string',
            'answers.*.is_correct' => 'required|boolean',
        ]);

        $question = new Question([
            'quiz_id' => $quiz->id,
            'text' => $validated['text'],
            'type' => $validated['type'] ?? 'text',
            'media_url' => $validated['media_url'] ?? null,
            'sub_category_id' => $validated['sub_category_id'] ?? null,
            'order' => $validated['order'] ?? 0,
        ]);
        $question->save();

        foreach ($validated['answers'] as $answerData) {
            $answer = new Answer([
                'question_id' => $question->id,
                'text' => $answerData['text'],
                'is_correct' => $answerData['is_correct'],
            ]);
            $answer->save();
        }

        $question->load('answers');
        return response()->json($question, 201);
    }

    // Mettre à jour une question et ses réponses (remplace totalement)
    public function update(Request $request, $id)
    {
        $question = Question::findOrFail($id);
        $quiz = $question->quiz;
        $user = $request->user();

        if ($user->id !== $quiz->user_id && ! $user->isSuperAdmin()) {
            return response()->json(['message' => 'Action non autorisée.'], 403);
        }

        $validated = $request->validate([
            'text' => 'sometimes|string',
            'type' => 'in:text,image,audio',
            'media_url' => 'nullable|string',
            'sub_category_id' => 'nullable|exists:sub_categories,id',
            'order' => 'integer',
            'answers' => 'sometimes|array|size:4',
            'answers.*.id' => 'sometimes|exists:answers,id', // pour mettre à jour existantes
            'answers.*.text' => 'required_with:answers|string',
            'answers.*.is_correct' => 'required_with:answers|boolean',
        ]);

        // Mise à jour de la question
        $question->update($request->only(['text', 'type', 'media_url', 'sub_category_id', 'order']));

        // Si des réponses sont fournies, on les remplace
        if ($request->has('answers')) {
            // Supprime les anciennes réponses
            $question->answers()->delete();
            // Crée les nouvelles
            foreach ($validated['answers'] as $answerData) {
                $answer = new Answer([
                    'question_id' => $question->id,
                    'text' => $answerData['text'],
                    'is_correct' => $answerData['is_correct'],
                ]);
                $answer->save();
            }
        }

        $question->load('answers');
        return response()->json($question);
    }

    // Supprimer une question
    public function destroy(Request $request, $id)
    {
        $question = Question::findOrFail($id);
        $quiz = $question->quiz;
        $user = $request->user();

        if ($user->id !== $quiz->user_id && ! $user->isSuperAdmin()) {
            return response()->json(['message' => 'Action non autorisée.'], 403);
        }

        $question->delete();
        return response()->json(['message' => 'Question supprimée.']);
    }
}
