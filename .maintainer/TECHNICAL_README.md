# Technical README

Τι χρειάζεται για να ξαναστηθεί το project μετά από `git clone`: εργαλεία, εντολές και πού βρίσκεται το καθένα. Το υλικό για τους φοιτητές είναι στα [README.md](../README.md), [install.md](../install.md), [MySQL.md](../MySQL.md) και [web-flask.md](../web-flask.md). Αυτό το αρχείο αφορά μόνο όποιον συντηρεί το repo. Όλες οι εντολές παρακάτω τρέχουν από τη **ρίζα** του repo, όχι από τον φάκελο `.maintainer/`.

## 1. Τι περιέχει το repo

| Αρχείο / φάκελος | Τι είναι | Πώς αλλάζει |
|------------------|----------|-------------|
| `README.md` | οδηγός για να ξεκινήσει κανείς μια Flask εφαρμογή | απλό Markdown |
| `install.md` | εγκατάσταση Python και εργαλείων (Linux, Windows, WSL) | απλό Markdown |
| `MySQL.md` | οδηγίες για τοπική MySQL (ZIP, archive, apt, Docker) | απλό Markdown |
| `web-flask.md` | η παρουσίαση (Marp): web και Flask | Markdown + Marp, βλ. §3 |
| `diagrams/*.html` | **η πηγή** των διαγραμμάτων της παρουσίασης | βλ. §4 |
| `diagrams/render.sh` | εξάγει τα `diagrams/*.html` σε `images/web-flask/*.svg` | |
| `diagrams/profile/hua-flask.md` | το στυλ των διαγραμμάτων (χρώματα, γραμματοσειρές) για το skill diagram-design | |
| `diagrams/*.mmd` | τα αρχικά Mermaid. **Δεν χρησιμοποιούνται πια**: μένουν μόνο ως αναφορά για το περιεχόμενο | |
| `images/web-flask/*.svg` | τα διαγράμματα όπως τα δείχνει η παρουσίαση (παράγονται από τα `.html`) | μόνο μέσω `render.sh` |
| `images/virtualenv.svg` | το διάγραμμα των virtual environments στο README | γραμμένο με το χέρι, επεξεργάζεται απευθείας |
| `images/flask-app.svg` | το διάγραμμα του αντικειμένου `app` στο README (ενότητα 2), στο στυλ hua-flask | γραμμένο με το χέρι, επεξεργάζεται απευθείας |
| `images/url-to-function.svg` | από το URL στη συνάρτηση (host → IP → server → route) στο README (ενότητα 3), στο στυλ hua-flask | γραμμένο με το χέρι, επεξεργάζεται απευθείας |

Τα SVG στο `images/` είναι committed, ώστε η παρουσίαση και το README να φαίνονται αμέσως μετά το clone, χωρίς build.

## 2. Εργαλεία

| Εργαλείο | Για | Υποχρεωτικό; |
|----------|-----|--------------|
| Node.js + npm | για το Marp CLI | για export της παρουσίασης |
| [Marp CLI](https://github.com/marp-team/marp-cli) (`@marp-team/marp-cli`) | export σε HTML / PDF / PNG | για export της παρουσίασης |
| Chromium ή Chrome | το χρησιμοποιεί το Marp για PDF/PNG και για προεπισκόπηση των SVG | για export |
| Γραμματοσειρές **Noto Sans**, **Noto Serif**, **Noto Sans Mono** | τα διαγράμματα τις ζητούν για τα ελληνικά | **ναι**: χωρίς αυτές τα διαγράμματα αλλάζουν εμφάνιση |
| Python 3 | το `render.sh` και οι έλεγχοι του diagram-design | για να αλλάξει κάποιο διάγραμμα |
| [Claude Code](https://claude.com/claude-code) + plugin **diagram-design** | δημιουργία/επεξεργασία διαγραμμάτων και τα scripts εξαγωγής | για να αλλάξει κάποιο διάγραμμα |
| VS Code + extension **Marp for VS Code** (`marp-team.marp-vscode`) | ζωντανή προεπισκόπηση της παρουσίασης | προαιρετικό |
| `librsvg` (`rsvg-convert`), ImageMagick (`montage`) | γρήγορος έλεγχος SVG, contact sheets με όλες τις διαφάνειες | προαιρετικό |
| mermaid-cli (`mmdc`) | μόνο αν θέλουμε να δούμε τα παλιά `.mmd` | προαιρετικό |

Οι εκδόσεις με τις οποίες φτιάχτηκε (Δεκέμβριος 2026): Marp CLI 4.2.3, Chromium 159, Python 3.14, diagram-design 2.6.249.

### Arch / Garuda

```bash
sudo pacman -S nodejs npm chromium python noto-fonts librsvg imagemagick
sudo npm install -g @marp-team/marp-cli
```

### Ubuntu / Debian

```bash
sudo apt install nodejs npm chromium-browser python3 fonts-noto-core librsvg2-bin imagemagick
sudo npm install -g @marp-team/marp-cli
```

Έλεγχος ότι υπάρχουν και οι τρεις γραμματοσειρές (πρέπει να τυπώσει τρεις γραμμές):

```bash
fc-list : family | grep -x -E "Noto (Sans|Serif|Sans Mono)"
```

Αν λείπει το `Noto Sans Mono`, εγκαταστήστε το πακέτο Noto της διανομής που το περιέχει, ή κατεβάστε το από <https://fonts.google.com/noto>.

### Windows / macOS

Node.js από <https://nodejs.org>, μετά `npm install -g @marp-team/marp-cli`. Χρησιμοποιείται ο Chrome ή ο Edge που υπάρχει ήδη. Τις Noto γραμματοσειρές τις κατεβάζετε από <https://fonts.google.com/noto> και τις εγκαθιστάτε.

## 3. Η παρουσίαση (`web-flask.md`)

**Προεπισκόπηση:** ανοίξτε το `web-flask.md` στο VS Code με το extension Marp και πατήστε το κουμπί preview. Οι εικόνες είναι τοπικά αρχεία, οπότε φαίνονται κατευθείαν.

**Export** (από τη ρίζα του repo):

```bash
marp --allow-local-files web-flask.md -o web-flask.html    # ένα αρχείο HTML
marp --allow-local-files web-flask.md -o web-flask.pdf     # PDF
marp --allow-local-files --images png web-flask.md -o slides/s.png   # μία PNG ανά διαφάνεια
```

- Το `--allow-local-files` χρειάζεται για PDF/PNG, αλλιώς οι εικόνες λείπουν.
- Αν το Marp δεν βρίσκει browser: `--browser-path /usr/bin/chromium` (ή η διαδρομή του Chrome).
- Τα αρχεία του export (`web-flask.html`, `.pdf`, `slides/`) δεν τα κάνουμε commit.

**Κανόνες γραφής στο Marp** (για να μη χαλάσει η εμφάνιση):

- Οι διαφάνειες χωρίζονται με `---`. Το στυλ (χρώματα, μεγέθη γραμμάτων) είναι στο frontmatter στην αρχή του αρχείου.
- Κάθε παράγραφος γράφεται **σε μία γραμμή**: το Marp κάνει αλλαγή γραμμής σε κάθε newline.
- Διαφάνεια με πολύ περιεχόμενο: `<!-- _class: small -->` ή `<!-- _class: smaller -->` πριν από τον τίτλο.
- Εικόνα στο δεξί μέρος: `![bg right:50% fit](images/web-flask/xx.svg)`. Εικόνα στο κέντρο: `![center w:1150](...)` ή `![center h:400](...)`.
- Μετά από κάθε αλλαγή, κάντε export σε PNG και ελέγξτε ότι καμία διαφάνεια δεν ξεχειλίζει. Για όλες μαζί σε μία εικόνα:

  ```bash
  cd slides && montage $(ls s.*.png | sort -V) -tile 4x -geometry 640x360+4+4 sheet.png
  ```

## 4. Τα διαγράμματα

Κάθε διάγραμμα της παρουσίασης είναι ένα αυτόνομο HTML με inline SVG στο `diagrams/`, φτιαγμένο με το skill **diagram-design** του Claude Code. Η παρουσίαση δείχνει το SVG που εξάγεται από αυτό στο `images/web-flask/`, με το ίδιο όνομα.

### Στήσιμο (μία φορά ανά μηχάνημα)

1. Εγκαταστήστε το plugin στο Claude Code:

   ```
   /plugin marketplace add cathrynlavery/diagram-design
   /plugin install diagram-design@diagram-design
   ```

2. Αντιγράψτε το προφίλ στυλ εκεί που το ψάχνει το skill:

   ```bash
   mkdir -p ~/.diagram-design/profiles
   cp diagrams/profile/hua-flask.md ~/.diagram-design/profiles/
   ```

3. (Προαιρετικό) Για να το διαλέγει αυτόματα το Claude σε αυτό το repo, φτιάξτε στη ρίζα ένα αρχείο `.diagram-design` με περιεχόμενο:

   ```
   profile: hua-flask
   ```

   Χωρίς αυτό, πείτε στο Claude ρητά «χρησιμοποίησε το προφίλ hua-flask».

**Το στυλ** (λεπτομέρειες στο `diagrams/profile/hua-flask.md`):

- Χρώματα: χαρτί `#fdfcfa`, μελάνι `#2d3142`, πορτοκαλί `#c8470d`. Το πορτοκαλί είναι το `#e8590c` των τίτλων, σκουρότερο για να διαβάζεται ως κείμενο.
- Γραμματοσειρές συστήματος Noto (καμία από το Google Fonts, γιατί τα SVG μπαίνουν ως `<img>` και δεν φορτώνουν web fonts).
- Κάθε διάγραμμα έχει το μέγεθος (`viewBox`) που πιάνει στη διαφάνεια: π.χ. 640×720 για `bg right:50%`, οπότε εμφανίζεται 1:1.

### Αλλαγή σε ένα διάγραμμα

1. Αλλάξτε το `diagrams/<όνομα>.html`. Μικρές αλλαγές (ένα κείμενο, ένα χρώμα) γίνονται με το χέρι μέσα στο `<svg>`. Για μεγαλύτερες, ζητήστε από το Claude Code, π.χ. «με το diagram-design, πρόσθεσε στο diagrams/08-dns.html έναν κόμβο για…».
2. Εξαγωγή σε SVG:

   ```bash
   ./diagrams/render.sh 08-dns     # ένα
   ./diagrams/render.sh            # όλα
   ```

   Το `render.sh` βρίσκει μόνο του το `export_svg.py` του plugin στο `~/.claude/plugins/cache/`. Αν δεν το βρει: `DD_SKILL=/path/to/skills/diagram-design ./diagrams/render.sh`.

3. Έλεγχοι του skill (δομή, προσβασιμότητα, επικαλύψεις, συνδέσεις):

   ```bash
   DD=$(ls -d ~/.claude/plugins/cache/diagram-design/diagram-design/*/skills/diagram-design | sort -V | tail -1)
   python3 $DD/scripts/self_check.py --offline diagrams/08-dns.html
   python3 $DD/scripts/verify_geometry.py diagrams/08-dns.html
   ```

4. Δείτε το αποτέλεσμα όπως θα το δείξει το Marp (Chromium, μέγεθος = `viewBox`):

   ```bash
   chromium --headless --no-sandbox --hide-scrollbars --window-size=744,720 \
     --screenshot=/tmp/08-dns.png "file://$PWD/images/web-flask/08-dns.svg"
   ```

   Μετά ξανακάντε export την παρουσίαση και ελέγξτε τη διαφάνεια.

### Νέο διάγραμμα

Ζητήστε το από το Claude Code με το diagram-design και το προφίλ `hua-flask`. Δώστε του το όνομα (`diagrams/32-xxx.html`), τη θέση στη διαφάνεια (π.χ. `bg right:50%` → 640×720, ή `center w:1150` → πλάτος 1152) και ότι το κείμενο είναι ελληνικά. Μετά `./diagrams/render.sh 32-xxx` και προσθέστε την εικόνα στο `web-flask.md`.

## 5. Συχνά προβλήματα

| Πρόβλημα | Λύση |
|----------|------|
| Τα ελληνικά στα διαγράμματα φαίνονται με άλλη γραμματοσειρά ή ως κουτάκια | λείπουν οι Noto γραμματοσειρές (§2) |
| Στο PDF/PNG δεν φαίνονται οι εικόνες | προσθέστε `--allow-local-files` |
| `marp`: δεν βρίσκει browser | `--browser-path /usr/bin/chromium` |
| `render.sh`: «Δεν βρέθηκε το export_svg.py» | εγκαταστήστε το plugin (§4) ή ορίστε `DD_SKILL` |
| Μια διαφάνεια ξεχειλίζει | `<!-- _class: small -->`, μικρότερο `w:`/`h:` στην εικόνα, ή σπάστε τη σε δύο |
| Οι προτάσεις σπάνε σε περίεργα σημεία | μια παράγραφος έχει γραφτεί σε πολλές γραμμές: ενώστε τη σε μία |
