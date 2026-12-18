
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('cities', function (Blueprint $table) {
            $table->id();

            $table->foreignId('region_id')
                ->constrained('regions')
                ->restrictOnDelete();

            $table->string('nom_ar');
            $table->string('nom_fr');
            $table->string('nom_en');

            $table->decimal('latitude', 10, 7)->nullable();
            $table->decimal('longitude', 10, 7)->nullable();

            $table->timestamps();

            $table->unique(['region_id', 'nom_fr']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('cities');
    }
};
