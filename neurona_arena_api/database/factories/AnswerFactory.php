<?php

namespace Database\Factories;

use App\Models\Question;
use Illuminate\Database\Eloquent\Factories\Factory;

class AnswerFactory extends Factory
{
    public function definition(): array
    {
        $letters = ['A', 'B', 'C', 'D'];
        return [
            'question_id' => Question::factory(),
            'letter' => fake()->randomElement($letters),
            'answer_text' => fake()->sentence(5),
            'is_correct' => false,
        ];
    }

    public function correct(): static
    {
        return $this->state(fn (array $attributes) => [
            'is_correct' => true,
        ]);
    }

    public function forLetter(string $letter): static
    {
        return $this->state(fn (array $attributes) => [
            'letter' => $letter,
        ]);
    }
}
