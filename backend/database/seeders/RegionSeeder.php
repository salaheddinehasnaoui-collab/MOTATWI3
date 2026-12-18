<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Region;

class RegionSeeder extends Seeder
{
    public function run(): void
    {
        $regions = [
            ['Tanger-Tétouan-Al Hoceïma', 'طنجة-تطوان-الحسيمة', 'Tangier-Tetouan-Al Hoceima'],
            ['L’Oriental', 'الشرق', 'The Oriental'],
            ['Fès-Meknès', 'فاس-مكناس', 'Fes-Meknes'],
            ['Rabat-Salé-Kénitra', 'الرباط-سلا-القنيطرة', 'Rabat-Sale-Kenitra'],
            ['Béni Mellal-Khénifra', 'بني ملال-خنيفرة', 'Beni Mellal-Khenifra'],
            ['Casablanca-Settat', 'الدار البيضاء-سطات', 'Casablanca-Settat'],
            ['Marrakech-Safi', 'مراكش-آسفي', 'Marrakech-Safi'],
            ['Drâa-Tafilalet', 'درعة-تافيلالت', 'Draa-Tafilalet'],
            ['Souss-Massa', 'سوس-ماسة', 'Souss-Massa'],
            ['Guelmim-Oued Noun', 'كلميم-واد نون', 'Guelmim-Oued Noun'],
            ['Laâyoune-Sakia El Hamra', 'العيون-الساقية الحمراء', 'Laayoune-Sakia El Hamra'],
            ['Dakhla-Oued Ed-Dahab', 'الداخلة-وادي الذهب', 'Dakhla-Oued Ed-Dahab'],
        ];

        foreach ($regions as $region) {
            Region::updateOrCreate(
                ['nom_fr' => $region[0]],
                [
                    'nom_ar' => $region[1],
                    'nom_en' => $region[2],
                ]
            );
        }
    }
}