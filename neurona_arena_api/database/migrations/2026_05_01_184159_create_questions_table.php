<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('questions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('quiz_id')->constrained()->onDelete('cascade');
            $table->integer('round_number')->default(1); // 1,2,3,4
            $table->integer('question_order')->default(0);
            $table->text('question_text');
            $table->enum('media_type', ['none', 'image', 'audio'])->default('none');
            $table->string('media_url')->nullable();
            $table->enum('difficulty', ['facile', 'moyen', 'difficile'])->default('moyen');
            $table->integer('timer_seconds')->nullable();
            $table->text('explanation')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('questions');
    }
};
