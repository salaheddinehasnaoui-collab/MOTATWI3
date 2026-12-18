
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reports', function (Blueprint $table) {
            $table->id();

            $table->foreignId('reporter_id')
                ->constrained('users')
                ->restrictOnDelete();

            $table->foreignId('activity_id')
                ->nullable()
                ->constrained('activities')
                ->nullOnDelete();

            $table->foreignId('association_id')
                ->nullable()
                ->constrained('associations')
                ->nullOnDelete();

            $table->string('motif');
            $table->text('description')->nullable();

            $table->enum('statut', [
                'pending',
                'reviewed',
                'resolved',
                'rejected'
            ])->default('pending');

            $table->timestamps();

            $table->index('statut');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reports');
    }
};
