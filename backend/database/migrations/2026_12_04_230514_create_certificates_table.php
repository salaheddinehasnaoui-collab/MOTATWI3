
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('certificates', function (Blueprint $table) {
            $table->id();

            $table->foreignId('attendance_id')
                ->unique()
                ->constrained('attendances')
                ->restrictOnDelete();

            $table->string('numero_certificat')->unique();
            $table->string('fichier_pdf')->nullable();

            $table->date('date_emission');

            $table->string('verification_token')->unique();

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('certificates');
    }
};
