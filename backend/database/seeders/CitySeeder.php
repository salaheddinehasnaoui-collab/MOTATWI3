<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Region;
use App\Models\City;

class CitySeeder extends Seeder
{
    public function run(): void
    {
        $cities = [
            ['Tanger-Tétouan-Al Hoceïma', 'Tanger', 'طنجة', 'Tangier'],
            ['Tanger-Tétouan-Al Hoceïma', 'Tétouan', 'تطوان', 'Tetouan'],
            ['Tanger-Tétouan-Al Hoceïma', 'Al Hoceïma', 'الحسيمة', 'Al Hoceima'],
            ['Tanger-Tétouan-Al Hoceïma', 'Chefchaouen', 'شفشاون', 'Chefchaouen'],

            ['L’Oriental', 'Oujda', 'وجدة', 'Oujda'],
            ['L’Oriental', 'Nador', 'الناظور', 'Nador'],
            ['L’Oriental', 'Berkane', 'بركان', 'Berkane'],
            ['L’Oriental', 'Driouch', 'الدريوش', 'Driouch'],

            ['Fès-Meknès', 'Fès', 'فاس', 'Fes'],
            ['Fès-Meknès', 'Meknès', 'مكناس', 'Meknes'],
            ['Fès-Meknès', 'Taza', 'تازة', 'Taza'],
            ['Fès-Meknès', 'Ifrane', 'إفران', 'Ifrane'],

            ['Rabat-Salé-Kénitra', 'Rabat', 'الرباط', 'Rabat'],
            ['Rabat-Salé-Kénitra', 'Salé', 'سلا', 'Sale'],
            ['Rabat-Salé-Kénitra', 'Kénitra', 'القنيطرة', 'Kenitra'],

            ['Béni Mellal-Khénifra', 'Béni Mellal', 'بني ملال', 'Beni Mellal'],
            ['Béni Mellal-Khénifra', 'Khénifra', 'خنيفرة', 'Khenifra'],

            ['Casablanca-Settat', 'Casablanca', 'الدار البيضاء', 'Casablanca'],
            ['Casablanca-Settat', 'Settat', 'سطات', 'Settat'],
            ['Casablanca-Settat', 'El Jadida', 'الجديدة', 'El Jadida'],

            ['Marrakech-Safi', 'Marrakech', 'مراكش', 'Marrakech'],
            ['Marrakech-Safi', 'Safi', 'آسفي', 'Safi'],
            ['Marrakech-Safi', 'Essaouira', 'الصويرة', 'Essaouira'],

            ['Drâa-Tafilalet', 'Errachidia', 'الرشيدية', 'Errachidia'],
            ['Drâa-Tafilalet', 'Ouarzazate', 'ورزازات', 'Ouarzazate'],

            ['Souss-Massa', 'Agadir', 'أكادير', 'Agadir'],
            ['Souss-Massa', 'Taroudant', 'تارودانت', 'Taroudant'],

            ['Guelmim-Oued Noun', 'Guelmim', 'كلميم', 'Guelmim'],
            ['Laâyoune-Sakia El Hamra', 'Laâyoune', 'العيون', 'Laayoune'],
            ['Dakhla-Oued Ed-Dahab', 'Dakhla', 'الداخلة', 'Dakhla'],
        ];

        foreach ($cities as $cityData) {
            $region = Region::where('nom_fr', $cityData[0])->first();

            if (!$region) {
                continue;
            }

            City::updateOrCreate(
                [
                    'region_id' => $region->id,
                    'nom_fr' => $cityData[1],
                ],
                [
                    'nom_ar' => $cityData[2],
                    'nom_en' => $cityData[3],
                ]
            );
        }
    }
}