<?php

namespace Database\Factories;

use App\Models\Quiz;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class QuizShareFactory extends Factory
{
    public function definition(): array
    {
        $permissions = ['view', 'edit'];

        return [
            'quiz_id' => Quiz::factory(),
            'shared_by' => User::factory(),
            'shared_to' => User::factory(),
            'permission' => fake()->randomElement($permissions),
            'max_uses' => fake()->optional(0.5)->numberBetween(1, 100),
            'use_count' => fake()->numberBetween(0, 20),
            'expires_at' => fake()->optional(0.4)->dateTimeBetween('+1 day', '+6 months'),
            'is_active' => true,
        ];
    }

    public function expired(): static
    {
        return $this->state(fn (array $attributes) => [
            'expires_at' => fake()->dateTimeBetween('-6 months', '-1 day'),
            'is_active' => true,
        ]);
    }

    public function inactive(): static
    {
        return $this->state(fn (array $attributes) => [
            'is_active' => false,
        ]);
    }

    public function unlimited(): static
    {
        return $this->state(fn (array $attributes) => [
            'max_uses' => null,
        ]);
    }
}
