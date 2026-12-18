
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('attendances', function (Blueprint $table) {
            $table->id();

            $table->foreignId('application_id')
                ->unique()
                ->constrained('applications')
                ->restrictOnDelete();

            $table->string('qr_token')->unique();

            $table->dateTime('heure_arrivee')->nullable();
            $table->dateTime('heure_depart')->nullable();

            $table->decimal('heures_validees', 5, 2)
                ->default(0);

            $table->enum('statut', [
                'pending_validation',
                'present',
                'absent',
                'validated'
            ])->default('pending_validation');

            $table->foreignId('validated_by')
                ->nullable()
                ->constrained('users')
                ->nullOnDelete();

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('attendances');
    }
};
