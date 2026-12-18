
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('activities', function (Blueprint $table) {
            $table->id();

            $table->foreignId('association_id')
                ->constrained('associations')
                ->restrictOnDelete();

            $table->foreignId('category_id')
                ->nullable()
                ->constrained('categories')
                ->nullOnDelete();

            $table->foreignId('city_id')
                ->nullable()
                ->constrained('cities')
                ->nullOnDelete();

            $table->string('titre');
            $table->text('description');

            $table->string('image')->nullable();
            $table->string('adresse')->nullable();

            $table->decimal('latitude', 10, 7)->nullable();
            $table->decimal('longitude', 10, 7)->nullable();

            $table->dateTime('date_debut');
            $table->dateTime('date_fin');
            $table->dateTime('date_limite')->nullable();

            $table->unsignedInteger('nombre_places');

            $table->enum('statut', [
                'draft',
                'published',
                'full',
                'completed',
                'cancelled'
            ])->default('draft');

            $table->timestamps();

            $table->index(['city_id', 'category_id', 'statut']);
            $table->index('date_debut');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('activities');
    }
};
