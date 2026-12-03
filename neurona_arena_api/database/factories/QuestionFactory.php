<?php

namespace Database\Factories;

use App\Models\Quiz;
use Illuminate\Database\Eloquent\Factories\Factory;

class QuestionFactory extends Factory
{
    public function definition(): array
    {
        $mediaTypes = ['none', 'image', 'audio'];
        $difficulties = ['facile', 'moyen', 'difficile'];
        $roundNumber = fake()->numberBetween(1, 4);

        // Timer par défaut selon le round
        $defaultTimers = [1 => 15, 2 => 8, 3 => 12, 4 => 15];

        return [
            'quiz_id' => Quiz::factory(),
            'round_number' => $roundNumber,
            'question_order' => fake()->numberBetween(0, 20),
            'question_text' => fake()->optional(0.9)->sentence(8) . ' ?',
            'media_type' => fake()->randomElement($mediaTypes),
            'media_url' => fake()->optional(0.3)->imageUrl(),
            'difficulty' => fake()->randomElement($difficulties),
            'timer_seconds' => $defaultTimers[$roundNumber] ?? 15,
            'explanation' => fake()->optional(0.6)->paragraph(),
        ];
    }

    public function forRound(int $round): static
    {
        $defaultTimers = [1 => 15, 2 => 8, 3 => 12, 4 => 15];
        return $this->state(fn (array $attributes) => [
            'round_number' => $round,
            'timer_seconds' => $defaultTimers[$round] ?? 15,
        ]);
    }

    public function withImage(): static
    {
        return $this->state(fn (array $attributes) => [
            'media_type' => 'image',
            'media_url' => 'https://picsum.photos/seed/' . fake()->uuid . '/400/300',
        ]);
    }

    public function withAudio(): static
    {
        return $this->state(fn (array $attributes) => [
            'media_type' => 'audio',
            'media_url' => 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-' . fake()->numberBetween(1, 8) . '.mp3',
        ]);
    }
}
