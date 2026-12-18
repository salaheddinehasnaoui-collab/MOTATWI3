
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('applications', function (Blueprint $table) {
            $table->id();

            $table->foreignId('activity_id')
                ->constrained('activities')
                ->restrictOnDelete();

            $table->foreignId('volunteer_id')
                ->constrained('users')
                ->restrictOnDelete();

            $table->enum('statut', [
                'pending',
                'accepted',
                'rejected',
                'cancelled'
            ])->default('pending');

            $table->dateTime('date_candidature');
            $table->text('message')->nullable();

            $table->timestamps();

            $table->unique(['activity_id', 'volunteer_id']);
            $table->index(['activity_id', 'statut']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('applications');
    }
};
