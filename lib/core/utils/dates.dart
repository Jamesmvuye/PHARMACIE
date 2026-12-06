/// Minuit (heure locale) du jour de [d].
DateTime debutDuJour(DateTime d) => DateTime(d.year, d.month, d.day);

/// Minuit du jour suivant [d].
DateTime debutDuJourSuivant(DateTime d) => DateTime(d.year, d.month, d.day + 1);

/// Premier jour du mois de [d], à minuit.
DateTime debutDuMois(DateTime d) => DateTime(d.year, d.month);

/// Premier jour du mois suivant [d], à minuit.
DateTime debutDuMoisSuivant(DateTime d) => DateTime(d.year, d.month + 1);
