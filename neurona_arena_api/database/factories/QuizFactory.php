<?php

namespace Database\Factories;

use App\Models\Category;
use App\Models\SubCategory;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class QuizFactory extends Factory
{
    public function definition(): array
    {
        $gameModes = ['1_player', '2_players', '3_players', '4_players'];
        $difficulties = ['facile', 'moyen', 'difficile'];
        $languages = ['fr', 'en', 'es', 'de'];
        $sources = ['manual', 'deepseek', 'import'];
        $statuses = ['draft', 'published'];

        return [
            'title' => fake()->sentence(3),
            'description' => fake()->optional(0.8)->paragraph(),
            'user_id' => User::factory(),
            'category_id' => Category::factory(),
            'subcategory_id' => SubCategory::factory(),
            'language' => fake()->randomElement($languages),
            'source' => fake()->randomElement($sources),
            'status' => fake()->randomElement($statuses),
            'difficulty' => fake()->randomElement($difficulties),
            'game_mode' => fake()->randomElement($gameModes),
            'is_public' => fake()->boolean(80),
            'play_count' => fake()->numberBetween(0, 5000),
            'deepseek_prompt' => fake()->optional(0.3)->sentence(),
            'created_at' => fake()->dateTimeBetween('-6 months', 'now'),
        ];
    }

    public function published(): static
    {
        return $this->state(fn (array $attributes) => [
            'status' => 'published',
        ]);
    }

    public function draft(): static
    {
        return $this->state(fn (array $attributes) => [
            'status' => 'draft',
        ]);
    }

    public function public(): static
    {
        return $this->state(fn (array $attributes) => [
            'is_public' => true,
        ]);
    }

    public function private(): static
    {
        return $this->state(fn (array $attributes) => [
            'is_public' => false,
        ]);
    }

    public function forGameMode(string $mode): static
    {
        return $this->state(fn (array $attributes) => [
            'game_mode' => $mode,
        ]);
    }
}
