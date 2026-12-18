
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <style>
        body {
            font-family: DejaVu Sans, sans-serif;
            text-align: center;
            color: #263238;
            padding: 35px;
        }

        .certificate {
            border: 8px double #287a58;
            padding: 35px;
            height: 440px;
        }

        h1 {
            color: #287a58;
            font-size: 34px;
            margin-bottom: 10px;
        }

        h2 {
            font-size: 27px;
            margin: 25px 0;
        }

        .name {
            font-size: 25px;
            font-weight: bold;
            color: #287a58;
        }

        .details {
            font-size: 16px;
            line-height: 2;
        }

        .footer {
            margin-top: 30px;
            font-size: 12px;
            color: #666;
        }
    </style>
</head>
<body>
    <div class="certificate">

        <h1>MOTATWI3</h1>
        <h2>Certificat de Participation</h2>

        <p class="details">
            Nous certifions que
        </p>

        <p class="name">
            {{ $volunteer->prenom }} {{ $volunteer->nom }}
        </p>

        <p class="details">
            a participé à l'activité
            <strong>{{ $activity->titre }}</strong>
            organisée par
            <strong>{{ $association->nom }}</strong>.
        </p>

        <p class="details">
            Nombre d'heures validées :
            <strong>{{ $heures }} heures</strong>
        </p>

        <p class="details">
            Date d'émission :
            {{ $dateEmission->format('d/m/Y') }}
        </p>

        <div class="footer">
            <p>Numéro : {{ $numero }}</p>
            <p>Token de vérification : {{ $verificationToken }}</p>
        </div>

    </div>
</body>
</html>
