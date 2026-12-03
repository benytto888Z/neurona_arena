<?php

namespace Database\Seeders;

use App\Models\Quiz;
use App\Models\Question;
use App\Models\Answer;
use App\Models\User;
use App\Models\Category;
use App\Models\SubCategory;
use Illuminate\Database\Seeder;

class QuizExampleSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::where('email', 'superadmin@neurona.com')->first();
        $category = Category::where('name', 'Sport')->first();
        $subcategory = SubCategory::where('name', 'Football')->first();

        $quiz = Quiz::create([
            'title' => 'Football Legend Quiz',
            'description' => 'Testez vos connaissances sur le football',
            'user_id' => $user->id,
            'category_id' => $category->id,
            'subcategory_id' => $subcategory->id,
            'language' => 'fr',
            'source' => 'manual',
            'status' => 'published',
            'difficulty' => 'moyen',
            'game_mode' => '3_players',
            'is_public' => true,
        ]);

        // Manche 1 - La Sélection (9 questions)
        $questions1 = [
            ['text' => 'Qui a remporté la Coupe du Monde 2018 ?', 'correct' => 'France'],
            ['text' => 'Quel joueur a le plus de Ballons d\'Or ?', 'correct' => 'Lionel Messi'],
            ['text' => 'Quel pays a remporté l\'Euro 2016 ?', 'correct' => 'Portugal'],
        ];

        foreach ($questions1 as $index => $q) {
            $question = Question::create([
                'quiz_id' => $quiz->id,
                'round_number' => 1,
                'question_order' => $index,
                'question_text' => $q['text'],
                'media_type' => 'none',
                'difficulty' => 'moyen',
                'timer_seconds' => 15,
            ]);

            $answers = [
                ['letter' => 'A', 'text' => 'France', 'correct' => $q['correct'] === 'France'],
                ['letter' => 'B', 'text' => 'Croatie', 'correct' => $q['correct'] === 'Croatie'],
                ['letter' => 'C', 'text' => 'Belgique', 'correct' => $q['correct'] === 'Belgique'],
                ['letter' => 'D', 'text' => 'Angleterre', 'correct' => $q['correct'] === 'Angleterre'],
            ];

            foreach ($answers as $answer) {
                Answer::create([
                    'question_id' => $question->id,
                    'letter' => $answer['letter'],
                    'answer_text' => $answer['text'],
                    'is_correct' => $answer['correct'],
                ]);
            }
        }
    }
}
