
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('activity_translations', function (Blueprint $table) {
            $table->id();

            $table->foreignId('activity_id')
                ->constrained('activities')
                ->cascadeOnDelete();

            $table->string('langue', 2);
            $table->string('titre');
            $table->text('description');

            $table->timestamps();

            $table->unique(['activity_id', 'langue']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('activity_translations');
    }
};
