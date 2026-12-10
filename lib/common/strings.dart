/// Textele din interfața aplicației, adunate într-un singur loc, ca să fie ușor de găsit și de
/// schimbat.
library;

/// Numele aplicației, afișat de sistem și în bara de sus a primului ecran.
const String appName = 'Emojillion';

/// Textul afișat în câmpul de căutare cât timp e gol.
const String searchHint = 'Search emojis';

/// Butonul de filtrare care arată toate grupurile.
const String allCategories = 'All';

/// Mesajul afișat când nu există niciun emoji potrivit.
const String noEmojisFound = 'No emojis found';

/// Eticheta câmpului în care scrii numărul de emoji-uri.
const String countLabel = 'How many?';

/// Indiciul afișat sub câmp când numărul nu e valid; $max pune numărul în text, ca ${max} din
/// JavaScript.
String countHint(String max) => 'Enter a number from 1 to $max';

/// Butonul care deschide ploaia de emoji-uri.
const String showAction = 'Show';

/// Butonul care trimite emoji-urile altor aplicații.
const String sendAction = 'Send';

/// Butonul care copiază emoji-urile în clipboard.
const String copyAction = 'Copy';

/// Indiciul din partea de jos a ploii.
const String tapToStop = 'tap to stop';

/// Mesajul afișat după copiere.
const String copiedSnack = 'Copied!';

/// Mesajul afișat când trimiterea sau copierea nu reușește.
const String sendFailedSnack = "That's too many for sharing. Try a smaller number.";
