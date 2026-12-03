<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Utilisateurs
       /* $this->call(SuperAdminSeeder::class);*/

        // Catégories et sous-catégories (TOUTES les catégories populaires)
        $this->call(CategorySeeder::class);

        // Quiz d'exemple (optionnel)
        $this->call(QuizExampleSeeder::class);
    }
}
