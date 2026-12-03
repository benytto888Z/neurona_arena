<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Quiz;
use App\Models\Question;
use App\Models\Answer;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class QuizController extends Controller
{
    // Liste des quiz accessibles par l'utilisateur connecté
    public function index(Request $request)
    {
        $user = $request->user();
        // Si superadmin, il peut voir tous les quiz
        if ($user->isSuperAdmin()) {
            $quizzes = Quiz::with(['user', 'category', 'subCategory'])->get();
        } else {
            // Pour un utilisateur normal : ses quiz + publics + partagés avec lui
            $quizzes = $user->viewableQuizzes()->with(['user', 'category', 'subCategory'])->get();
        }
        return response()->json($quizzes);
    }

    // Création d'un quiz complet (métadonnées + questions + réponses)
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'title' => 'required|string|max:255',
            'description' => 'nullable|string',
            'category_id' => 'nullable|exists:categories,id',
            'subcategory_id' => 'nullable|exists:sub_categories,id',
            'estimated_duration' => 'nullable|integer|min:1',
            'is_public' => 'boolean',
            'cover_image' => 'nullable|string', // pour l'instant un texte, plus tard un fichier
            'questions' => 'required|array|min:1',
            'questions.*.text' => 'required|string',
            'questions.*.type' => 'in:text,image,audio',
            'questions.*.media_url' => 'nullable|string',
            'questions.*.subcategory_id' => 'nullable|exists:sub_categories,id',
            'questions.*.answers' => 'required|array|size:4',
            'questions.*.answers.*.text' => 'required|string',
            'questions.*.answers.*.is_correct' => 'required|boolean',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $validated = $validator->validated();

        // Crée le quiz
        $quiz = new Quiz();
        $quiz->user_id = $request->user()->id;
        $quiz->title = $validated['title'];
        $quiz->description = $validated['description'] ?? null;
        $quiz->category_id = $validated['category_id'] ?? null;
        $quiz->subcategory_id = $validated['subcategory_id'] ?? null;
        $quiz->estimated_duration = $validated['estimated_duration'] ?? null;
        $quiz->is_public = $validated['is_public'] ?? true;
        $quiz->cover_image = $validated['cover_image'] ?? null;
        $quiz->save(); // quiz_id généré automatiquement

        // Ajoute les questions et réponses
        foreach ($validated['questions'] as $index => $questionData) {
            $question = new Question([
                'quiz_id' => $quiz->id,
                'text' => $questionData['text'],
                'type' => $questionData['type'] ?? 'text',
                'media_url' => $questionData['media_url'] ?? null,
                'subcategory_id' => $questionData['subcategory_id'] ?? null,
                'order' => $index,
            ]);
            $question->save();

            foreach ($questionData['answers'] as $answerData) {
                $answer = new Answer([
                    'question_id' => $question->id,
                    'text' => $answerData['text'],
                    'is_correct' => $answerData['is_correct'],
                ]);
                $answer->save();
            }
        }

        // Recharge le quiz avec ses relations
        $quiz->load(['questions.answers', 'category', 'subCategory']);

        return response()->json($quiz, 201);
    }

    // Afficher un quiz spécifique (vérifie l'accès)
    public function show(Request $request, $id)
    {
        $quiz = Quiz::with(['questions.answers', 'user', 'category', 'subCategory'])->findOrFail($id);

        $user = $request->user();
        if (! $quiz->isAccessibleBy($user)) {
            return response()->json(['message' => 'Accès non autorisé à ce quiz.'], 403);
        }

        return response()->json($quiz);
    }

    // Mise à jour des métadonnées du quiz (propriétaire ou superadmin)
    public function update(Request $request, $id)
    {
        $quiz = Quiz::findOrFail($id);
        $user = $request->user();

        // Vérifie si l'utilisateur peut modifier
        if ($user->id !== $quiz->user_id && ! $user->isSuperAdmin()) {
            return response()->json(['message' => 'Action non autorisée.'], 403);
        }

        $validated = $request->validate([
            'title' => 'sometimes|string|max:255',
            'description' => 'nullable|string',
            'category_id' => 'nullable|exists:categories,id',
            'subcategory_id' => 'nullable|exists:sub_categories,id',
            'estimated_duration' => 'nullable|integer|min:1',
            'is_public' => 'boolean',
            'cover_image' => 'nullable|string',
        ]);

        $quiz->update($validated);

        return response()->json($quiz);
    }

    // Suppression d'un quiz (propriétaire ou superadmin)
    public function destroy(Request $request, $id)
    {
        $quiz = Quiz::findOrFail($id);
        $user = $request->user();

        if ($user->id !== $quiz->user_id && ! $user->isSuperAdmin()) {
            return response()->json(['message' => 'Action non autorisée.'], 403);
        }

        $quiz->delete();

        return response()->json(['message' => 'Quiz supprimé.']);
    }
}
