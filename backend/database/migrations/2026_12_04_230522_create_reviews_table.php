
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reviews', function (Blueprint $table) {
            $table->id();

            $table->foreignId('activity_id')
                ->constrained('activities')
                ->restrictOnDelete();

            $table->foreignId('volunteer_id')
                ->constrained('users')
                ->restrictOnDelete();

            $table->unsignedTinyInteger('note');
            $table->text('commentaire')->nullable();

            $table->timestamps();

            $table->unique(['activity_id', 'volunteer_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reviews');
    }
};
