# Flask Demo

Οδηγός εργαστηρίου: πώς ξεκινάμε μια web εφαρμογή με το **Flask** σε Python, βήμα‑βήμα, από ένα άδειο φάκελο
μέχρι μια εφαρμογή με φόρμες και βάση δεδομένων **MySQL**.

> **Πριν ξεκινήσετε:** εγκαταστήστε την Python και τα υπόλοιπα εργαλεία σύμφωνα με το **[install.md](install.md)**.

## Περιεχόμενα

- [1. Προετοιμασία: virtual environment](#1-προετοιμασία-virtual-environment)
- [2. Η πρώτη εφαρμογή](#2-η-πρώτη-εφαρμογή)
- [3. Path variables](#3-path-variables)
- [4. HTML με templates (Jinja2)](#4-html-με-templates-jinja2)
- [5. Ρυθμίσεις με αρχείο .env](#5-ρυθμίσεις-με-αρχείο-env)
- [6. Logging](#6-logging)
- [7. Bootstrap](#7-bootstrap)
- [8. Φόρμες με Flask-WTF](#8-φόρμες-με-flask-wtf)
- [9. Βάση δεδομένων MySQL](#9-βάση-δεδομένων-mysql)
- [Συχνά προβλήματα](#συχνά-προβλήματα)
- [Links](#links)

---

## 1. Προετοιμασία: virtual environment

Κάθε Python project έχει τις δικές του βιβλιοθήκες (dependencies). Για να μην «μπλέκουν» με αυτές άλλων projects ή
του συστήματος, τις εγκαθιστούμε σε ένα **virtual environment**: έναν φάκελο μέσα στο project που έχει δικό του
`python` και `pip`.

### 1.1 Τι είναι ένα virtual environment και γιατί το χρειαζόμαστε

#### Το πρόβλημα

Όταν γράφουμε `pip install flask` **χωρίς** virtual environment, το Flask μπαίνει στον φάκελο `site-packages` της
Python του συστήματος. Αυτός ο φάκελος είναι **ένας** και τον μοιράζονται **όλα** τα projects του υπολογιστή. Αυτό
φέρνει τρία προβλήματα.

1. **Διαφορετικές εκδόσεις του ίδιου πακέτου.** Έστω ότι έχουμε δύο projects:

   - το **Project A**, μια παλιότερη εφαρμογή που γράφτηκε με **Flask 2.2** και δεν έχει ενημερωθεί,
   - το **Project B**, μια νέα εφαρμογή με **Flask 3.1**.

   Στο `site-packages` χωράει **μία μόνο** έκδοση από κάθε πακέτο. Όταν εγκαταστήσουμε το Flask 3.1 για το B, το
   `pip` **σβήνει** το Flask 2.2, και το A σταματά να δουλεύει (π.χ. κάτι που χρησιμοποιούσε αφαιρέθηκε στο Flask 3).
   Αν ξαναβάλουμε το 2.2, χαλάει το B. Το ίδιο γίνεται και με τα πακέτα που φέρνει μαζί του το Flask (Werkzeug,
   Jinja2 κ.λπ.). Αυτό το αδιέξοδο το λέμε *dependency hell*.
2. **Διαφορετικές εκδόσεις της Python.** Το A μπορεί να έχει δοκιμαστεί μόνο με Python 3.10 και το B να θέλει
   Python 3.12 για νέες δυνατότητες της γλώσσας. Χωρίς virtual environment, όλα τρέχουν με όποια Python βρίσκει
   πρώτη το terminal.
3. **Το ίδιο το λειτουργικό σύστημα.** Στο Linux, πολλά εργαλεία του συστήματος είναι γραμμένα σε Python και
   χρησιμοποιούν τα πακέτα της Python του συστήματος. Αν τα αλλάξουμε με `sudo pip install`, μπορεί να χαλάσουμε
   το σύστημα. Γι' αυτό οι νεότερες εκδόσεις των Debian/Ubuntu **αρνούνται** το `pip install` έξω από
   virtual environment, με το μήνυμα `error: externally-managed-environment`.

#### Η λύση

Ένα **virtual environment (venv)** είναι ένας φάκελος (εμείς τον λέμε `.venv`) μέσα στο project, που έχει:

- **δικό του `site-packages`**, όπου μπαίνουν τα πακέτα **μόνο αυτού** του project,
- **δικό του `python` και `pip`**, που είναι συνδεδεμένα με **μία συγκεκριμένη** εγκατάσταση της Python, αυτή με την
  οποία φτιάχτηκε το venv.

Έτσι κάθε project έχει τις δικές του εκδόσεις πακέτων, και μπορεί να έχει και τη δική του έκδοση της Python:

![Χωρίς virtual environment, όλα τα projects μοιράζονται το ίδιο site-packages και την ίδια Python, και η εγκατάσταση του Flask 3.1 για το Project B χαλάει το Project A. Με virtual environments, κάθε project έχει δικό του .venv με δικά του πακέτα, και κάθε .venv δείχνει στην Python με την οποία φτιάχτηκε: το A στην 3.10, τα B και C στην 3.12.](images/virtualenv.svg)

Επιπλέον:

- **Δεν θέλει `sudo`.** Όλα γράφονται μέσα στον φάκελο του project.
- **Αναπαραγωγιμότητα.** Με το `requirements.txt` ([1.6](#16-εγκατάσταση-του-flask)) ένας συνάδελφος, ο διδάσκων
  ή ένας server στήνει **ακριβώς** τα ίδια πακέτα, στις ίδιες εκδόσεις.
- **Φτιάχνεται ξανά εύκολα.** Αν κάτι μπερδευτεί, σβήνουμε τον φάκελο `.venv` και τον ξαναφτιάχνουμε σε λίγα δευτερόλεπτα
  με `python3 -m venv .venv` και `pip install -r requirements.txt`. Ο κώδικάς μας δεν επηρεάζεται.

#### Τι έχει μέσα ο φάκελος `.venv`

```
.venv/
├── pyvenv.cfg              ποια Python χρησιμοποιεί (home = /usr/bin, version = 3.12.3)
├── bin/                    (στα Windows: Scripts\)
│   ├── python  →  /usr/bin/python3.12      link στην Python του συστήματος
│   ├── pip                 το pip αυτού του venv
│   ├── flask               εντολές που έφεραν τα πακέτα (π.χ. το Flask)
│   └── activate            το script ενεργοποίησης
└── lib/python3.12/
    └── site-packages/      τα πακέτα του project (flask/, werkzeug/, jinja2/, ...)
```

Το venv **δεν** αντιγράφει ολόκληρη την Python: το `python` του είναι ένα link (στα Windows, ένα μικρό αντίγραφο)
προς την Python με την οποία φτιάχτηκε, και το `pyvenv.cfg` γράφει ποια είναι αυτή. Αυτό που αλλάζει είναι
**πού** ψάχνει και πού εγκαθιστά πακέτα: στο `.venv/lib/.../site-packages` και όχι σε αυτό του συστήματος.

> Επειδή το venv είναι δεμένο με μια συγκεκριμένη Python και με τη διαδρομή του φακέλου, **δεν** το μετακινούμε,
> **δεν** το αντιγράφουμε σε άλλο υπολογιστή και **δεν** το ανεβάζουμε στο git. Μεταφέρουμε μόνο το
> `requirements.txt` και φτιάχνουμε νέο venv.

#### Άλλη έκδοση της Python

Το venv παίρνει την έκδοση της Python με την οποία το φτιάχνουμε. Για μια **συγκεκριμένη** έκδοση, τη δίνουμε
ρητά (πρέπει να είναι ήδη εγκατεστημένη στον υπολογιστή, δείτε το [install.md](install.md#5-άλλη-έκδοση-της-python)):

| Linux / macOS                  | Windows                    |
|--------------------------------|----------------------------|
| `python3.10 -m venv .venv`     | `py -3.10 -m venv .venv`   |

Στα Windows, `py --list` δείχνει ποιες εκδόσεις είναι εγκατεστημένες.

### 1.2 Τι χρειάζεται

- **Python 3.9 ή νεότερη** (`python3 --version` ή, στα Windows, `py --version`).
- Ένας editor, π.χ. [Visual Studio Code](https://code.visualstudio.com/download) με το extension **Python**.

Πώς εγκαθίστανται, σε Linux, Windows και WSL, και τι κάνουμε αν κάτι δεν δουλεύει: **[install.md](install.md)**.

### 1.3 Φάκελος του project

```bash
mkdir flask-project
cd flask-project
```

### 1.4 Δημιουργία του virtual environment

| Linux / macOS            | Windows                |
|--------------------------|------------------------|
| `python3 -m venv .venv`  | `py -m venv .venv`     |

Δημιουργείται ο φάκελος `.venv` με την Python και τις βιβλιοθήκες της εφαρμογής μας. **Αυτόν τον φάκελο δεν τον
πειράζουμε** και **δεν** τον ανεβάζουμε στο git (είναι ήδη στο [.gitignore](.gitignore)).

### 1.5 Ενεργοποίηση

| Linux / macOS                 | Windows (Command Prompt)   | Windows (PowerShell)          |
|-------------------------------|----------------------------|-------------------------------|
| `source .venv/bin/activate`   | `.venv\Scripts\activate`   | `.venv\Scripts\Activate.ps1`  |

Το prompt αλλάζει και δείχνει το ενεργό virtual environment:

```
user@pc:~/flask-project$              →   (.venv) user@pc:~/flask-project$
```

**Όποτε δουλεύουμε στο project, το virtual environment πρέπει να είναι ενεργό.** Αλλιώς το `pip` και το `flask`
είναι του συστήματος και όχι του project.

Η ενεργοποίηση δεν κάνει κάτι μαγικό: βάζει τον φάκελο `.venv/bin` (στα Windows `.venv\Scripts`) **πρώτο** στη
μεταβλητή `PATH`. Έτσι, όταν γράφουμε `python`, `pip` ή `flask`, το terminal βρίσκει πρώτα αυτά του venv. Το
βλέπουμε με:

| Linux / macOS     | Windows          |
|-------------------|------------------|
| `which python`    | `where python`   |

```
$ which python
/usr/bin/python
$ source .venv/bin/activate
(.venv) $ which python
/home/user/flask-project/.venv/bin/python
```

Γι' αυτό η ενεργοποίηση ισχύει **μόνο για το συγκεκριμένο terminal**: σε κάθε νέο terminal την ξανακάνουμε. Το
VS Code, όταν διαλέξουμε το `.venv` ως interpreter (**Ctrl+Shift+P → Python: Select Interpreter**), την κάνει
μόνο του στα νέα terminals.

> Στο PowerShell, αν βγει σφάλμα ότι *running scripts is disabled*, τρέξτε μία φορά
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, ή χρησιμοποιήστε Command Prompt.

### 1.6 Εγκατάσταση του Flask

```bash
pip install flask
```

Τι εγκαταστάθηκε (το Flask φέρνει μαζί και τα Werkzeug, Jinja2, click, itsdangerous κ.ά.):

```bash
pip list
```

Αποθηκεύουμε τις βιβλιοθήκες σε ένα αρχείο, ώστε κάποιος άλλος να στήσει **ακριβώς** το ίδιο περιβάλλον:

```bash
pip freeze -l > requirements.txt     # αποθήκευση
pip install -r requirements.txt      # εγκατάσταση σε άλλο μηχάνημα
```

Το `requirements.txt` **ανεβαίνει** στο git (ο φάκελος `.venv` όχι).

### 1.7 Απενεργοποίηση

Όταν τελειώσουμε:

```bash
deactivate
```

---

## 2. Η πρώτη εφαρμογή

Φτιάχνουμε το αρχείο `main.py`:

```python
from flask import Flask

app = Flask(__name__)


@app.route('/')
def hello():
    return 'Hello World!'
```

- `Flask(__name__)`: ο constructor παίρνει ένα όρισμα, το [`__name__`](https://docs.python.org/3/library/__main__.html),
  δηλαδή το όνομα του βασικού module της εφαρμογής. Από αυτό το Flask βρίσκει πού είναι οι φάκελοι `templates` και
  `static`.
- `@app.route('/')`: ο **decorator** συνδέει το URL `/` με τη συνάρτηση `hello`. Ό,τι επιστρέφει η συνάρτηση
  είναι η απάντηση που βλέπει ο browser.

> **Τι είναι ένας decorator.** Στην Python οι συναρτήσεις είναι κι αυτές αντικείμενα: μπορούμε να τις δώσουμε ως
> όρισμα σε άλλη συνάρτηση. Ένας **decorator** είναι μια συνάρτηση που παίρνει μια συνάρτηση και κάνει κάτι με αυτήν:
> την καταγράφει κάπου ή την «τυλίγει» με επιπλέον συμπεριφορά. Το `@` πάνω από το `def` είναι απλώς συντομογραφία.
> Αυτό:
>
> ```python
> @decorator
> def f():
>     ...
> ```
>
> είναι το ίδιο με αυτό:
>
> ```python
> def f():
>     ...
> f = decorator(f)
> ```
>
> Ένα μικρό παράδειγμα που τυλίγει μια συνάρτηση ώστε να τυπώνει μήνυμα πριν από κάθε κλήση:
>
> ```python
> def log_calls(func):
>     def wrapper(*args, **kwargs):
>         print(f'καλείται η {func.__name__}')
>         return func(*args, **kwargs)
>     return wrapper
>
> @log_calls
> def add(a, b):
>     return a + b
>
> add(2, 3)    # τυπώνει «καλείται η add» και επιστρέφει 5
> ```
>
> Στο Flask, το `@app.route('/')` είναι decorator **με όρισμα**: το `app.route('/')` επιστρέφει έναν decorator, που
> γράφει τη `hello` στον πίνακα των routes του `app` με κλειδί το `/` και την αφήνει κατά τα άλλα ίδια. Δηλαδή
> ισοδυναμεί με `hello = app.route('/')(hello)`. Η `hello` δεν καλείται εκείνη τη στιγμή: θα την καλέσει το `app`
> όταν έρθει request για το `/`.

### Το αντικείμενο `app`

Το `app` **είναι** η εφαρμογή μας. Είναι ένα αντικείμενο της κλάσης `Flask` που κρατάει όλα όσα της
δηλώνουμε:

- τον **πίνακα των routes**: κάθε `@app.route(...)` προσθέτει μια γραμμή «URL → συνάρτηση».
- τις **ρυθμίσεις** (`app.config`), π.χ. το `SECRET_KEY` (ενότητα 8) και τα στοιχεία της βάσης.
- τον **logger** (`app.logger`, ενότητα 6), τα templates, τα extensions κ.λπ.

Το `app` όμως **δεν ακούει μόνο του σε κάποια θύρα**. Είναι ένα αντικείμενο που ακολουθεί το πρότυπο
[WSGI](https://peps.python.org/pep-3333/): ένας **web server** δέχεται τη σύνδεση από τον browser, διαβάζει το HTTP
request και το δίνει στο `app`. Το `app` βρίσκει στον πίνακα το route που ταιριάζει, καλεί τη συνάρτηση και
επιστρέφει την απάντηση, την οποία ο server στέλνει πίσω στον browser:

![Ο browser στέλνει GET / στον development server, που ξεκίνησε με flask run και ακούει στη θύρα 5000. Ο server καλεί το αντικείμενο app μέσω WSGI. Το app κρατάει τον πίνακα των routes, το app.config και το app.logger. Βρίσκει ότι το / αντιστοιχεί στη hello(), την καλεί, και το 'Hello World!' γυρίζει μέσω του server στον browser ως 200 OK. Στην παραγωγή, το ίδιο app το σερβίρει το Gunicorn με gunicorn main:app.](images/flask-app.svg)

### Γιατί `flask --app main run`

Γι' αυτό το `main.py` δεν «τρέχει» μόνο του: αν δώσουμε `python main.py`, η Python φτιάχνει το `app`, δηλώνει το
route και τελειώνει, χωρίς να ξεκινήσει κανένας server. Χρειαζόμαστε κάποιον να φορτώσει το `app` και να το
σερβίρει. Αυτό κάνει η εντολή `flask`, που εγκαταστάθηκε μαζί με το Flask στο venv:

```bash
flask --app main run
```

- `--app main`: φόρτωσε (κάνε `import`) το module `main`, δηλαδή το αρχείο `main.py`. Μέσα του το `flask` ψάχνει
  μια μεταβλητή με όνομα `app` (ή `application`). Αν την είχαμε ονομάσει αλλιώς, θα γράφαμε `--app main:myapp`.
- `run`: ξεκίνα τον **development server** του Flask, που ακούει στη θύρα 5000 και περνάει κάθε request στο `app`.

Ο διαχωρισμός «εφαρμογή» / «server» έχει νόημα: ο ίδιος κώδικας, χωρίς καμία αλλαγή, σερβίρεται στην παραγωγή από
έναν κανονικό WSGI server, π.χ. `gunicorn main:app`, αντί για τον development server.

> Θα δείτε και τον παλιό τρόπο, με `app.run()` στο τέλος του αρχείου:
>
> ```python
> if __name__ == '__main__':
>     app.run(debug=True)
> ```
>
> Τότε το `python main.py` ξεκινάει τον ίδιο development server. Δουλεύει, αλλά η εντολή `flask` είναι ο τρόπος
> που προτείνει σήμερα το Flask, και δεν χρειάζεται να αλλάξουμε κώδικα για να αλλάξουμε θύρα ή debug mode.

```
 * Serving Flask app 'main'
 * Debug mode: off
WARNING: This is a development server. Do not use it in a production deployment.
 * Running on http://127.0.0.1:5000
Press CTRL+C to quit
```

Ανοίγουμε τον browser στο <http://localhost:5000> και βλέπουμε `Hello World!`.

Ο development server ακούει στη θύρα **5000**. Για άλλη θύρα:

```bash
flask --app main run --port 6000
```

### Debug mode

Στο **debug mode** ο server ξαναφορτώνει μόνος του τον κώδικα κάθε φορά που κάνουμε save, και στα σφάλματα δείχνει
αναλυτική σελίδα με το traceback:

```bash
flask --app main run --debug
```

Από εδώ και πέρα τρέχουμε πάντα έτσι. **Ποτέ** debug mode σε παραγωγή: η σελίδα σφάλματος επιτρέπει εκτέλεση κώδικα.

---

## 3. Path variables

Μέρη του URL μπορούν να γίνουν παράμετροι της συνάρτησης:

```python
@app.route('/hello/<string:username>')
def say_hello(username):
    return f'Hello {username}'


@app.route('/number/<int:num>')
def get_number(num):
    return f'Number {num}'
```

- <http://localhost:5000/hello/maria> → `Hello maria`
- <http://localhost:5000/number/5> → `Number 5`
- <http://localhost:5000/number/abc> → **404 Not Found**: το `int:` δέχεται μόνο ακέραιους, οπότε το URL δεν
  ταιριάζει με κανένα route.

Άλλοι converters: `float`, `path` (string που περιέχει και `/`), `uuid`.

### Από το URL στη συνάρτηση

Τι γίνεται από τη στιγμή που γράφουμε <http://localhost:5000/hello/maria> στον browser μέχρι να κληθεί η
`say_hello`; Κάθε κομμάτι του URL χρησιμοποιείται σε άλλο βήμα:

![Το URL http://localhost:5000/hello/maria χωρίζεται σε scheme, host, port και path. Βήμα 1: το localhost γίνεται IP 127.0.0.1 από το αρχείο hosts του λειτουργικού (για ένα πραγματικό όνομα, όπως www.hua.gr, από DNS server). Βήμα 2: ο browser ανοίγει σύνδεση TCP στο 127.0.0.1:5000, όπου ακούει ο development server, και στέλνει GET /hello/maria. Βήμα 3: ο server δίνει το path στο app, που το συγκρίνει με τον πίνακα των routes· ταιριάζει με το /hello/<string:username> της say_hello, με username = 'maria'. Βήμα 4: το app καλεί say_hello(username='maria'), που επιστρέφει 'Hello maria', και αυτό φτάνει στον browser ως 200 OK.](images/url-to-function.svg)

1. **Host → IP.** Το όνομα `localhost` μεταφράζεται σε διεύθυνση IP. Για το `localhost` η απάντηση είναι πάντα
   `127.0.0.1` (ο ίδιος μας ο υπολογιστής) και τη δίνει το ίδιο το λειτουργικό. Για ένα πραγματικό όνομα, π.χ.
   `www.hua.gr`, τη δίνει ένας **DNS server**.
2. **IP + port → πρόγραμμα.** Η IP βρίσκει τον υπολογιστή και το port (`5000`) το πρόγραμμα μέσα σε αυτόν: τον
   development server που ξεκίνησε το `flask run`. Ο browser ανοίγει σύνδεση και στέλνει `GET /hello/maria`.
3. **Path → συνάρτηση.** Ο server δίνει το request στο `app`. Το `app` συγκρίνει το path με τα routes που
   καταχώρισαν οι decorators `@app.route(...)`, με τη σειρά, μέχρι να βρει ένα που ταιριάζει. Το κομμάτι
   `<string:username>` ταιριάζει με οτιδήποτε μέχρι το επόμενο `/`, εδώ το `maria`.
4. **Κλήση.** Το `app` καλεί `say_hello(username='maria')` και ό,τι επιστρέψει γίνεται η απάντηση `200 OK`. Αν
   κανένα route δεν ταιριάζει, καμία συνάρτηση δεν καλείται και η απάντηση είναι `404 Not Found`.

Το Flask ασχολείται **μόνο** με τα βήματα 3 και 4: τα 1 και 2 τα κάνουν ο browser και το λειτουργικό.

---

## 4. HTML με templates (Jinja2)

Θέλουμε μια φόρμα με ένα πεδίο `name`. Χρειαζόμαστε δύο ενέργειες στο ίδιο URL:

- `GET /name`: δείχνει τη φόρμα,
- `POST /name`: παίρνει τα δεδομένα της φόρμας.

Για να επιστρέψουμε HTML χρησιμοποιούμε ένα **template engine**. Το Flask έρχεται με το
[Jinja2](https://jinja.palletsprojects.com/). Τα templates μπαίνουν στον φάκελο `templates`. Για να μη γράφουμε
ξανά και ξανά τα ίδια (`<head>`, μενού κ.λπ.), φτιάχνουμε ένα **βασικό** template με «κενές» περιοχές (`block`),
που τις γεμίζουν τα υπόλοιπα.

Η δομή του project:

```
flask-project/
├── .venv/              το virtual environment (δεν το πειράζουμε)
├── __pycache__/        bytecode της Python (δημιουργείται μόνο του)
├── templates/
│   ├── base.html       το βασικό template
│   └── user_form.html  η φόρμα
├── main.py             ο κώδικας της εφαρμογής
└── requirements.txt
```

> Όταν τρέχουμε ένα πρόγραμμα, η Python το κάνει [compile σε bytecode](https://docs.python.org/3/glossary.html#term-bytecode)
> και το κρατά στον φάκελο `__pycache__`. Δεν τον ανεβάζουμε στο git.

`templates/base.html`:

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>{% block title %}{% endblock %} - FlaskApp</title>
</head>
<body>
    {% block content %}{% endblock %}
</body>
</html>
```

`templates/user_form.html`:

```html
{% extends 'base.html' %}

{% block content %}
<form method="post">
    <label for="name">Name</label>
    <br>
    <input type="text" id="name" name="name" placeholder="Enter your name">
    <br>
    <button type="submit">Submit</button>
</form>
{% endblock %}
```

Τα δύο αρχεία συνδέονται με το `{% extends 'base.html' %}`: το `user_form.html` «κληρονομεί» το `base.html` και
γεμίζει το `{% block content %}`.

Στο `main.py`:

```python
from flask import Flask, redirect, url_for, request, render_template

app = Flask(__name__)


@app.route('/')
def hello():
    return 'Hello World!'


@app.route('/hello/<string:username>')
def say_hello(username):
    return f'Hello {username}'


@app.route('/number/<int:num>')
def get_number(num):
    return f'Number {num}'


@app.route('/name', methods=['GET', 'POST'])
def get_name():
    if request.method == 'POST':
        user = request.form['name']
        return redirect(url_for('say_hello', username=user))
    return render_template('user_form.html')
```

- `request.form['name']`: η τιμή του πεδίου με `name="name"` της φόρμας.
- `url_for('say_hello', username=user)`: φτιάχνει το URL της συνάρτησης `say_hello`, π.χ. `/hello/maria`. Έτσι δεν
  γράφουμε URLs «με το χέρι».
- `redirect(...)`: λέει στον browser να πάει σε άλλο URL. Μετά από ένα POST κάνουμε **πάντα** redirect
  (μοτίβο *Post/Redirect/Get*), ώστε ένα refresh να μην ξαναστείλει τη φόρμα.

```bash
flask --app main run --debug
```

Ανοίγουμε το <http://localhost:5000/name>, γράφουμε ένα όνομα και πατάμε **Submit**: ο browser πηγαίνει στο
`/hello/<όνομα>`.

---

## 5. Ρυθμίσεις με αρχείο .env

Οι ρυθμίσεις (κωδικοί βάσης, μυστικά κλειδιά κ.λπ.) **δεν** γράφονται στον κώδικα. Δίνονται ως **μεταβλητές
περιβάλλοντος** (environment variables). Τοπικά, τις γράφουμε σε ένα αρχείο `.env` και τις φορτώνει η βιβλιοθήκη
[python-dotenv](https://pypi.org/project/python-dotenv/):

```bash
pip install python-dotenv
```

Αρχείο `.env` στον φάκελο του project:

```ini
APP_NAME=flask-intro
```

Στο `main.py`:

```python
import os
from dotenv import load_dotenv

dotenv_path = os.path.join(os.path.dirname(__file__), '.env')
if os.path.exists(dotenv_path):
    load_dotenv(dotenv_path)
else:
    raise RuntimeError('Not found application configuration')

print(f"APP_NAME is {os.environ.get('APP_NAME')}")
```

- `__file__` είναι η διαδρομή του τρέχοντος αρχείου (`main.py`), και `os.path.dirname(__file__)` ο φάκελός του.
  Έτσι το `.env` βρίσκεται ό,τι κι αν είναι ο τρέχων φάκελος του terminal.
- `os.environ.get('APP_NAME')` (ή `os.getenv('APP_NAME')`) διαβάζει μια μεταβλητή. Αν δεν υπάρχει, επιστρέφει `None`.

> **Το `.env` δεν ανεβαίνει ποτέ στο git** (είναι ήδη στο [.gitignore](.gitignore)): περιέχει κωδικούς. Για να
> ξέρει ένας συνάδελφος ποιες μεταβλητές χρειάζονται, ανεβάζουμε ένα `.env.example` με τα ονόματα και ψεύτικες τιμές.
> Σε έναν server, οι ίδιες μεταβλητές ορίζονται στο περιβάλλον του, και η Python τις βρίσκει εκεί.

> Όταν είναι εγκατεστημένο το `python-dotenv`, η εντολή `flask` φορτώνει **και μόνη της** το `.env` του τρέχοντος
> φακέλου. Το `load_dotenv` στον κώδικα χρειάζεται όταν η εφαρμογή ξεκινά με άλλον τρόπο (π.χ. `python main.py`).

---

## 6. Logging

Το [logging](https://docs.python.org/3/library/logging.html) καταγράφει τι κάνει η εφαρμογή, ώστε να εντοπίζουμε
προβλήματα. Κάθε μήνυμα έχει ένα **επίπεδο** (level):

| Level      | Πότε                                                                                   |
|------------|----------------------------------------------------------------------------------------|
| `CRITICAL` | Σοβαρό σφάλμα: η εφαρμογή ίσως σταματήσει ή δεν μπορεί να συνεχίσει σωστά.               |
| `ERROR`    | Συνέβη σφάλμα: μια λειτουργία δεν ολοκληρώθηκε.                                        |
| `WARNING`  | Κάτι απρόσμενο συνέβη ή πρόκειται να γίνει πρόβλημα.                                     |
| `INFO`     | Επιβεβαίωση ότι όλα δουλεύουν όπως πρέπει.                                              |
| `DEBUG`    | Λεπτομέρειες, χρήσιμες μόνο όταν ψάχνουμε ένα πρόβλημα.                                  |

Το Flask έχει έτοιμο logger, το `app.logger`:

```python
app = Flask(__name__)
app.logger.info('Environment variables initialized')
app.logger.warning('Something looks odd')
```

> Χωρίς `--debug`, ο logger δείχνει μόνο από `WARNING` και πάνω. Για να βλέπετε και τα `INFO`:
>
> ```python
> import logging
> app.logger.setLevel(logging.INFO)
> ```

---

## 7. Bootstrap

Για πιο όμορφες σελίδες χωρίς πολύ CSS, χρησιμοποιούμε το [Bootstrap](https://getbootstrap.com/docs/5.3/getting-started/introduction/)
μέσω της βιβλιοθήκης [Bootstrap-Flask](https://bootstrap-flask.readthedocs.io/en/stable/basic/):

```bash
pip install bootstrap-flask
```

Στο `main.py`:

```python
from flask_bootstrap import Bootstrap5

app = Flask(__name__)
bootstrap = Bootstrap5(app)
```

Και αλλάζουμε το `templates/base.html`:

```html
<!DOCTYPE html>
<html lang="en">
<head>
    {% block head %}
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    {% block styles %}
    {{ bootstrap.load_css() }}
    {% endblock %}

    <title>{% block title %}{% endblock %} - FlaskApp</title>
    {% endblock %}
</head>
<body>
    <nav class="navbar navbar-expand-lg bg-body-tertiary">
        <div class="container-fluid">
            <a class="navbar-brand" href="{{ url_for('hello') }}">FlaskApp</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav"
                    aria-controls="navbarNav" aria-expanded="false" aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav">
                    <li class="nav-item">
                        <a class="nav-link" href="{{ url_for('hello') }}">Home</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="{{ url_for('show_users') }}">Users</a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <main class="container mt-4">
        {% block content %}{% endblock %}
    </main>

    {% block scripts %}
    {{ bootstrap.load_js() }}
    {% endblock %}
</body>
</html>
```

> Το link `Users` δείχνει στη συνάρτηση `show_users`, που τη φτιάχνουμε στην [ενότητα 8](#8-φόρμες-με-flask-wtf).
> Μέχρι τότε, το `url_for('show_users')` βγάζει σφάλμα `BuildError`: σβήστε προσωρινά αυτό το `<li>`.

---

## 8. Φόρμες με Flask-WTF

Για πιο δομημένες φόρμες, με **έλεγχο (validation)** των τιμών και προστασία από
[CSRF](https://owasp.org/www-community/attacks/csrf), χρησιμοποιούμε το
[Flask-WTF](https://flask-wtf.readthedocs.io/) (βασίζεται στο [WTForms](https://wtforms.readthedocs.io/en/3.0.x/crash_course/)):

```bash
pip install Flask-WTF
```

Το Flask-WTF χρειάζεται ένα **μυστικό κλειδί** για το CSRF token. Το βάζουμε στο `.env`:

```ini
SECRET_KEY=άλλαξέ-με-σε-κάτι-μεγάλο-και-τυχαίο
```

Ένα τυχαίο κλειδί φτιάχνεται με `python -c "import secrets; print(secrets.token_hex(32))"`.

### 8.1 Το μοντέλο και η φόρμα

Στο `main.py` (τα routes των προηγούμενων ενοτήτων, π.χ. το `hello`, μένουν όπως ήταν):

```python
import os
from datetime import date

from flask import Flask, redirect, url_for, render_template
from flask_bootstrap import Bootstrap5
from flask_wtf import FlaskForm
from wtforms import StringField, IntegerField, SubmitField
from wtforms.validators import DataRequired, Length, NumberRange

app = Flask(__name__)
app.config['SECRET_KEY'] = os.environ.get('SECRET_KEY')
bootstrap = Bootstrap5(app)


class User:
    def __init__(self, name, surname, birth_year):
        self.name = name
        self.surname = surname
        self.birth_year = birth_year

    @property
    def age(self):
        return date.today().year - self.birth_year

    def __repr__(self):
        return f'User({self.name}, {self.surname}, {self.birth_year})'


class UserForm(FlaskForm):
    name = StringField('What is your name?', validators=[DataRequired(), Length(2, 40)])
    surname = StringField('What is your surname?', validators=[DataRequired(), Length(2, 40)])
    birth_year = IntegerField('Year of birth?', validators=[DataRequired(), NumberRange(1900, date.today().year)])
    submit = SubmitField('Submit')


users = []   # προσωρινά στη μνήμη· στην ενότητα 9 πάνε στη βάση


@app.route('/users')
def show_users():
    return render_template('users.html', users=users)


@app.route('/fuser', methods=['GET', 'POST'])
def show_user_form():
    form = UserForm()
    if form.validate_on_submit():
        user = User(form.name.data, form.surname.data, form.birth_year.data)
        users.append(user)
        app.logger.info('New user: %s', user)
        return redirect(url_for('show_users'))
    return render_template('fuser_form.html', form=form)
```

- `form.validate_on_submit()`: είναι `True` μόνο όταν το request είναι POST **και** όλοι οι validators περνούν.
  Αλλιώς ξαναδείχνουμε τη φόρμα, που τώρα έχει και τα μηνύματα λάθους.
- Η λίστα `users` ζει στη **μνήμη**: σε κάθε επανεκκίνηση του server (και σε κάθε save στο debug mode) χάνεται.
  Γι' αυτό χρειαζόμαστε βάση δεδομένων.

### 8.2 Τα templates

`templates/fuser_form.html`: το `render_form` του Bootstrap-Flask σχεδιάζει όλη τη φόρμα, μαζί με τα λάθη και
το κρυφό πεδίο CSRF:

```html
{% extends 'base.html' %}
{% from 'bootstrap5/form.html' import render_form %}

{% block title %}New user{% endblock %}

{% block content %}
<div class="row">
    <div class="col-md-10 col-lg-8 mx-auto">
        {{ render_form(form) }}
    </div>
</div>
{% endblock %}
```

`templates/users.html`:

```html
{% extends 'base.html' %}

{% block title %}Users{% endblock %}

{% block content %}
<table class="table">
    <thead>
        <tr>
            <th scope="col">Firstname</th>
            <th scope="col">Lastname</th>
            <th scope="col">Birth Year</th>
            <th scope="col">Age</th>
        </tr>
    </thead>
    <tbody>
        {% for user in users %}
        <tr>
            <td>{{ user.name }}</td>
            <td>{{ user.surname }}</td>
            <td>{{ user.birth_year }}</td>
            <td>{{ user.age }}</td>
        </tr>
        {% else %}
        <tr><td colspan="4">No users yet.</td></tr>
        {% endfor %}
    </tbody>
</table>
<a class="btn btn-primary" href="{{ url_for('show_user_form') }}">Add User</a>
{% endblock %}
```

Το `{{ ... }}` κάνει αυτόματα **escape** τις τιμές: αν κάποιος γράψει `<script>` στο όνομα, εμφανίζεται ως κείμενο
και δεν εκτελείται.

---

## 9. Βάση δεδομένων MySQL

Χρειαζόμαστε έναν MySQL server που τρέχει τοπικά: δείτε τις οδηγίες στο **[MySQL.md](MySQL.md)**.

### 9.1 Βάση, χρήστης και πίνακες

Συνδεθείτε ως `root` (`mysql -u root -h 127.0.0.1`) και φτιάξτε μια βάση και έναν χρήστη μόνο για την εφαρμογή.
Η εφαρμογή **δεν** συνδέεται ως `root`.

```sql
CREATE DATABASE flaskdb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'flaskuser'@'%' IDENTIFIED BY 'flaskpass';
GRANT ALL PRIVILEGES ON flaskdb.* TO 'flaskuser'@'%';
```

Μετά συνδεθείτε ως ο νέος χρήστης (`mysql -u flaskuser -p -h 127.0.0.1 flaskdb`) και φτιάξτε τους πίνακες:

```sql
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(100),
    birth_year INT
);

CREATE TABLE IF NOT EXISTS jobs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    description VARCHAR(100),
    user_id INT,
    FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS courses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE IF NOT EXISTS user_courses (
    user_id INT NOT NULL,
    course_id INT NOT NULL,
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, course_id),
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_course FOREIGN KEY (course_id) REFERENCES courses (id) ON DELETE CASCADE
);
```

- `users` – `jobs`: σχέση **ένα‑προς‑πολλά** (ένας χρήστης, πολλές δουλειές).
- `users` – `courses`: σχέση **πολλά‑προς‑πολλά**, μέσω του ενδιάμεσου πίνακα `user_courses`. Το
  `ON DELETE CASCADE` σβήνει τις εγγραφές ενός χρήστη όταν σβηστεί ο χρήστης.

### 9.2 Ο driver και τα στοιχεία σύνδεσης

Για να μιλήσει η Python με τη MySQL χρειάζεται έναν **driver**. Χρησιμοποιούμε το
[PyMySQL](https://pymysql.readthedocs.io/), γραμμένο εξ ολοκλήρου σε Python (δεν θέλει compiler):

```bash
pip install "pymysql[rsa]"
```

Το `[rsa]` φέρνει και τη βιβλιοθήκη `cryptography`, που τη χρειάζεται ο τρόπος πιστοποίησης της MySQL 8
(`caching_sha2_password`).

Στο `.env`:

```ini
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=flaskdb
DB_USER=flaskuser
DB_PASSWORD=flaskpass
```

> Γράφουμε `127.0.0.1` και όχι `localhost`: έτσι η σύνδεση γίνεται σίγουρα μέσω TCP (δείτε το [MySQL.md](MySQL.md#2-linux)).

### 9.3 Connection και cursor

- Το **connection** είναι η «γέφυρα» ανάμεσα στην εφαρμογή και τον MySQL server: μια ανοιχτή σύνδεση TCP, όπου
  έχει γίνει έλεγχος χρήστη/κωδικού. Διαχειρίζεται το session και τα **transactions**. Οι αλλαγές (`INSERT`,
  `UPDATE`, `DELETE`) **δεν** οριστικοποιούνται μέχρι να καλέσουμε `conn.commit()`. Αν κλείσει η σύνδεση χωρίς
  commit, χάνονται (rollback).
- Ο **cursor** είναι ο «εργάτης» που περνά τη γέφυρα: στέλνει τις εντολές SQL (`cur.execute(...)`) και κρατά τα
  αποτελέσματα, που τα διαβάζουμε ένα‑ένα (`fetchone()`) ή όλα μαζί (`fetchall()`).

Μια συνάρτηση που ανοίγει σύνδεση με τα στοιχεία του `.env`:

```python
import pymysql


def get_db_connection():
    return pymysql.connect(
        host=os.environ.get('DB_HOST', '127.0.0.1'),
        port=int(os.environ.get('DB_PORT', 3306)),
        user=os.environ.get('DB_USER'),
        password=os.environ.get('DB_PASSWORD'),
        database=os.environ.get('DB_NAME'),
        charset='utf8mb4',
    )
```

### 9.4 Από rows σε Python αντικείμενα

Ένα `SELECT` επιστρέφει «ωμά» δεδομένα. Το `cur.fetchall()` δίνει μια **λίστα από tuples**, ένα για κάθε γραμμή:

```python
[
    (1, 'Γιώργος', 'Παπαδόπουλος', 'gpap@mail.com', 1990),
    (2, 'Μαρία', 'Νικολάου', 'maria@mail.com', 1995),
]
```

Εδώ η πρόσβαση γίνεται με index: `row[0]` είναι το `id`, `row[1]` το όνομα κ.ο.κ. Με ένα **list comprehension**
περνάμε κάθε tuple στον constructor μιας κλάσης, και έτσι στο template γράφουμε `user.first_name` αντί για
`user[1]`, που είναι πολύ πιο ευανάγνωστο:

```python
class DBUser:
    def __init__(self, id, first_name, last_name, email, birth_year):
        self.id = id
        self.first_name = first_name
        self.last_name = last_name
        self.email = email
        self.birth_year = birth_year


def get_users():
    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute('SELECT id, first_name, last_name, email, birth_year FROM users')
            rows = cur.fetchall()
    return [DBUser(id=r[0], first_name=r[1], last_name=r[2], email=r[3], birth_year=r[4]) for r in rows]
    # εδώ ο cursor και η σύνδεση έχουν κλείσει αυτόματα
```

Το `with` κλείνει τον cursor και τη σύνδεση **πάντα**, ακόμα κι αν γίνει σφάλμα. Αν ξεχνάμε να τις κλείνουμε, οι
ανοιχτές συνδέσεις μαζεύονται και κάποια στιγμή ο server αρνείται νέες.

> Ένας cursor `pymysql.cursors.DictCursor` (`conn.cursor(pymysql.cursors.DictCursor)`) επιστρέφει κάθε γραμμή ως
> `dict` (`row['first_name']`) αντί για tuple.

### 9.5 Εισαγωγή: παράμετροι και commit

```python
def add_user(first_name, last_name, email, birth_year):
    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                'INSERT INTO users (first_name, last_name, email, birth_year) VALUES (%s, %s, %s, %s)',
                (first_name, last_name, email, birth_year),
            )
        conn.commit()
```

- Οι τιμές **δεν** μπαίνουν ποτέ μέσα στο string της SQL (π.χ. με f-string). Γράφουμε `%s` και τις δίνουμε
  ξεχωριστά, σε ένα tuple: ο driver τις κάνει σωστά escape και η εφαρμογή προστατεύεται από **SQL injection**.
- Ένα tuple με ένα στοιχείο γράφεται με κόμμα: `(user_id,)`.
- Χωρίς `conn.commit()` η εγγραφή **δεν** αποθηκεύεται.

### 9.6 Ερωτήματα με JOIN

Οι δουλειές μαζί με το όνομα του χρήστη:

```python
cur.execute(
    'SELECT jobs.name, jobs.description, jobs.user_id, users.first_name, users.last_name '
    'FROM jobs INNER JOIN users ON jobs.user_id = users.id'
)
```

Οι δουλειές ενός χρήστη:

```python
cur.execute(
    'SELECT jobs.name, jobs.description, jobs.user_id, users.first_name, users.last_name '
    'FROM jobs INNER JOIN users ON jobs.user_id = users.id '
    'WHERE jobs.user_id = %s',
    (user_id,),
)
```

Οι χρήστες που είναι γραμμένοι σε ένα μάθημα:

```python
cur.execute(
    'SELECT users.* FROM users '
    'JOIN user_courses ON users.id = user_courses.user_id '
    'JOIN courses ON user_courses.course_id = courses.id '
    'WHERE courses.id = %s',
    (course_id,),
)
```

### 9.7 Άσκηση

Αλλάξτε τα `/users` και `/fuser` της [ενότητας 8](#8-φόρμες-με-flask-wtf) ώστε να διαβάζουν και να γράφουν στον
πίνακα `users` (με `get_users()` και `add_user()`) αντί για τη λίστα στη μνήμη. Προσθέστε στη φόρμα και πεδίο
`email` (validator `Email()`, θέλει `pip install email-validator`). Επανεκκινήστε τον server: οι χρήστες
παραμένουν.

---

## Συχνά προβλήματα

Προβλήματα με την εγκατάσταση της Python: δείτε το [install.md](install.md#7-συχνά-προβλήματα).

| Σύμπτωμα | Αιτία / λύση |
|----------|--------------|
| `flask: command not found` ή `ModuleNotFoundError: No module named 'flask'` | Το virtual environment δεν είναι ενεργό. Ενεργοποιήστε το ([1.5](#15-ενεργοποίηση)). |
| `Address already in use` / η θύρα 5000 πιασμένη | Τρέχει ήδη άλλος server (ή, στο macOS, το AirPlay Receiver). Δώστε `--port 5001`. |
| `TemplateNotFound` | Το template δεν είναι στον φάκελο `templates`, δίπλα στο `main.py`, ή το όνομα δεν ταιριάζει. |
| `RuntimeError: A secret key is required` | Λείπει το `SECRET_KEY` (ενότητα 8). |
| `400 Bad Request: The CSRF token is missing` | Η φόρμα δεν έχει `{{ form.hidden_tag() }}` (το `render_form` το βάζει μόνο του). |
| `pymysql.err.OperationalError: (2003, "Can't connect ...")` | Ο MySQL server δεν τρέχει ή είναι σε άλλη θύρα. Δείτε το [MySQL.md](MySQL.md). |
| `(1045, "Access denied for user ...")` | Λάθος χρήστης/κωδικός στο `.env`, ή δεν έχει φτιαχτεί ο χρήστης (9.1). |
| `RuntimeError: 'cryptography' package is required` | `pip install "pymysql[rsa]"` (9.2). |
| Τα δεδομένα δεν αποθηκεύονται | Λείπει το `conn.commit()` (9.5). |

---

## Links

- [Flask – Quickstart](https://flask.palletsprojects.com/en/stable/quickstart/)
- [Jinja2 – Template Designer Documentation](https://jinja.palletsprojects.com/en/stable/templates/)
- [Jinja2 tutorial – template filters](https://ttl255.com/jinja2-tutorial-part-4-template-filters/)
- [Bootstrap-Flask](https://bootstrap-flask.readthedocs.io/en/stable/)
- [Flask-WTF](https://flask-wtf.readthedocs.io/) και [WTForms – Crash Course](https://wtforms.readthedocs.io/en/3.0.x/crash_course/)
- [Flask forms (python-adv-web-apps)](https://python-adv-web-apps.readthedocs.io/en/latest/flask_forms.html)
- [PyMySQL – User Guide](https://pymysql.readthedocs.io/en/latest/user/index.html)
- [Python logging HOWTO](https://docs.python.org/3/howto/logging.html)
