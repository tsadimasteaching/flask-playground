# Εγκατάσταση εργαλείων

Τι πρέπει να υπάρχει στον υπολογιστή πριν ξεκινήσουμε τον οδηγό του [README.md](README.md). Όλα τα υπόλοιπα (Flask,
βιβλιοθήκες) εγκαθίστανται μέσα στο virtual environment του project, όπως περιγράφει το README.

## Περιεχόμενα

- [1. Τι χρειάζεται](#1-τι-χρειάζεται)
- [2. Python στο Linux (Debian/Ubuntu)](#2-python-στο-linux-debianubuntu)
- [3. Python στα Windows](#3-python-στα-windows)
- [4. Windows με WSL](#4-windows-με-wsl)
- [5. Άλλη έκδοση της Python](#5-άλλη-έκδοση-της-python)
- [6. MySQL](#6-mysql)
- [7. Συχνά προβλήματα](#7-συχνά-προβλήματα)

---

## 1. Τι χρειάζεται

- **Python 3.9 ή νεότερη**. Έλεγχος: `python3 --version` ή, στα Windows, `py --version`.
- Ένας editor, π.χ. [Visual Studio Code](https://code.visualstudio.com/download) με το extension **Python**.
  Έχει και ενσωματωμένο terminal (**Terminal → New Terminal**).
- Για την ενότητα 9 του README: ένας **MySQL server** ([6](#6-mysql)).

## 2. Python στο Linux (Debian/Ubuntu)

Αν λείπουν:

```bash
sudo apt install python3 python3-venv python3-pip
```

Στο Debian/Ubuntu το module `venv` είναι ξεχωριστό πακέτο (`python3-venv`). Χωρίς αυτό, το `python3 -m venv .venv`
βγάζει σφάλμα *ensurepip is not available*.

## 3. Python στα Windows

1. Κατεβάζουμε τον installer από το <https://www.python.org/downloads/> ή, από terminal,
   `winget install Python.Python.3.12`.
2. Στην πρώτη οθόνη του installer τσεκάρουμε το **«Add python.exe to PATH»**.
3. Αφήνουμε επιλεγμένο το **py launcher** (είναι προεπιλογή). Όλες οι εντολές `py ...` του README το χρειάζονται.
4. Ανοίγουμε **νέο** terminal και ελέγχουμε με `py --version`.

Το module `venv` έρχεται μαζί με την Python από το python.org, οπότε στα Windows δεν χρειάζεται τίποτα άλλο. Το
ξεχωριστό πακέτο `python3-venv` υπάρχει μόνο στο Debian/Ubuntu.

> Αν η εντολή `python` ανοίγει το Microsoft Store ή δεν τυπώνει τίποτα, πρόκειται για «ψεύτικη» συντόμευση των
> Windows και όχι για την Python. Εγκαταστήστε την Python όπως παραπάνω ή απενεργοποιήστε τα `python.exe` και
> `python3.exe` στις **Ρυθμίσεις → Εφαρμογές → Ρυθμίσεις εφαρμογών για προχωρημένους → Ψευδώνυμα εκτέλεσης
> εφαρμογών** (App execution aliases).

## 4. Windows με WSL

Αν στα Windows έχετε [WSL](https://learn.microsoft.com/windows/wsl/install) (π.χ. Ubuntu), μπορείτε να δουλέψετε
εκεί αντί για τα «σκέτα» Windows. Τότε για το λειτουργικό είστε σε **Linux**: ακολουθείτε τις οδηγίες του
[2](#2-python-στο-linux-debianubuntu) και τις εντολές της στήλης **Linux / macOS** του README (`python3`,
`source .venv/bin/activate`), μέσα στο terminal του WSL.

Διαλέξτε **ένα** από τα δύο και μείνετε εκεί. Ένα `.venv` που φτιάχτηκε στο WSL δεν δουλεύει από τα Windows, και
το αντίστροφο (το ένα έχει `bin/`, το άλλο `Scripts\`).

- **Φάκελος του project:** μέσα στο σύστημα αρχείων του Linux, π.χ. `~/flask-project`, και **όχι** κάτω από το
  `/mnt/c/...`. Στο `/mnt/c` όλα είναι πολύ πιο αργά (το `pip install` και το auto‑reload του debug mode), και
  μπορεί να βγουν σφάλματα με τα δικαιώματα των αρχείων.
- **VS Code:** εγκαθιστάτε το VS Code στα **Windows** και το extension **WSL**. Από το terminal του WSL, μέσα στον
  φάκελο του project, γράφετε `code .`. Το VS Code ανοίγει συνδεδεμένο με το WSL (κάτω αριστερά γράφει
  «WSL: Ubuntu»), και εκεί εγκαθιστάτε το extension **Python** και διαλέγετε το `.venv` ως interpreter.
- **Browser:** η εφαρμογή ανοίγει κανονικά από τον browser των Windows στο <http://localhost:5000>. Αν δεν
  ανοίγει, τρέξτε τον server με `flask --app main run --host 0.0.0.0`.
- **MySQL:** βάλτε τη **μέσα στο WSL**, με τις οδηγίες για Linux του [MySQL.md](MySQL.md#2-linux). Μια MySQL
  εγκατεστημένη στα Windows δεν φαίνεται από το WSL στο `127.0.0.1`.

## 5. Άλλη έκδοση της Python

Για να φτιάξουμε venv με συγκεκριμένη έκδοση (README, ενότητα 1.1), η έκδοση πρέπει πρώτα να είναι εγκατεστημένη:

- **Windows:** `py --list` δείχνει ποιες εκδόσεις υπάρχουν. Νέες εκδόσεις κατεβαίνουν από το
  <https://www.python.org/downloads/> και μπαίνουν η μία δίπλα στην άλλη.
- **Linux:** ένα εργαλείο όπως το [pyenv](https://github.com/pyenv/pyenv) ή το [uv](https://docs.astral.sh/uv/)
  (`uv venv --python 3.10`) εγκαθιστά άλλες εκδόσεις στον φάκελο του χρήστη, χωρίς `sudo`.

## 6. MySQL

Για την ενότητα 9 του README χρειάζεται ένας MySQL server που τρέχει τοπικά. Οι οδηγίες (ZIP, archive, apt, Docker)
είναι στο **[MySQL.md](MySQL.md)**.

## 7. Συχνά προβλήματα

| Σύμπτωμα | Αιτία / λύση |
|----------|--------------|
| Windows: `'python' is not recognized ...` | Η Python δεν είναι στο `PATH`. Χρησιμοποιήστε `py` ή ξανατρέξτε τον installer με τσεκαρισμένο το «Add python.exe to PATH» ([3](#3-python-στα-windows)). |
| Windows: το `python` ανοίγει το Microsoft Store | Συντόμευση των Windows, όχι η Python. Εγκαταστήστε την από το python.org ή απενεργοποιήστε τα App execution aliases ([3](#3-python-στα-windows)). |
| Linux / WSL: `ensurepip is not available` στο `python3 -m venv` | Λείπει το πακέτο `python3-venv` ([2](#2-python-στο-linux-debianubuntu)). |
| WSL: το `pip install` και το auto‑reload είναι πολύ αργά | Το project είναι κάτω από το `/mnt/c/...`. Μεταφέρετέ το στο `~` του Linux ([4](#4-windows-με-wsl)). |
| WSL: `Can't connect to MySQL server on '127.0.0.1'` ενώ η MySQL τρέχει στα Windows | Το WSL δεν βλέπει τη MySQL των Windows στο `127.0.0.1`. Εγκαταστήστε τη MySQL μέσα στο WSL ([4](#4-windows-με-wsl)). |
