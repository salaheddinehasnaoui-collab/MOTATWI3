
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('association_translations', function (Blueprint $table) {
            $table->id();

            $table->foreignId('association_id')
                ->constrained('associations')
                ->cascadeOnDelete();

            $table->string('langue', 2);
            $table->string('nom');
            $table->text('description')->nullable();

            $table->timestamps();

            $table->unique(['association_id', 'langue']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('association_translations');
    }
};
