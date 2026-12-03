<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('quizzes', function (Blueprint $table) {
            $table->id();
            $table->string('quiz_id', 12)->unique();
            $table->string('title');
            $table->text('description')->nullable();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->foreignId('category_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('subcategory_id')->nullable()->constrained('sub_categories')->nullOnDelete();
            $table->enum('language', ['fr', 'en', 'es', 'de'])->default('fr');
            $table->enum('source', ['manual', 'deepseek', 'import'])->default('manual');
            $table->enum('status', ['draft', 'published'])->default('draft');
            $table->enum('difficulty', ['facile', 'moyen', 'difficile'])->default('moyen');
            $table->enum('game_mode', ['1_player', '2_players', '3_players', '4_players'])->default('3_players');
            $table->boolean('is_public')->default(true);
            $table->integer('play_count')->default(0);
            $table->text('deepseek_prompt')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('quizzes');
    }
};
