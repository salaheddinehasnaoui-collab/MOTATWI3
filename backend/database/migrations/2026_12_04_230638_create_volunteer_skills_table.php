
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('volunteer_skills', function (Blueprint $table) {
            $table->id();

            $table->foreignId('volunteer_id')
                ->constrained('users')
                ->cascadeOnDelete();

            $table->foreignId('skill_id')
                ->constrained('skills')
                ->cascadeOnDelete();

            $table->enum('niveau', [
                'beginner',
                'intermediate',
                'advanced'
            ])->default('beginner');

            $table->timestamps();

            $table->unique(['volunteer_id', 'skill_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('volunteer_skills');
    }
};
