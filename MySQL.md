# Εγκατάσταση της MySQL

Για τα εργαστήρια με Flask χρειαζόμαστε έναν **MySQL server** που να τρέχει τοπικά. Διαλέξτε **έναν** από τους
παρακάτω τρόπους.

## Περιεχόμενα

- [1. Windows, χωρίς δικαιώματα διαχειριστή (ZIP)](#1-windows-χωρίς-δικαιώματα-διαχειριστή-zip)
- [2. Linux](#2-linux)
  - [2.1 Χωρίς εγκατάσταση (archive)](#21-χωρίς-εγκατάσταση-archive)
  - [2.2 Εγκατάσταση με apt](#22-εγκατάσταση-με-apt-με-δικαιώματα-διαχειριστή)
- [3. Docker](#3-docker)
- [4. Σταμάτημα και επανεκκίνηση του server](#4-σταμάτημα-και-επανεκκίνηση-του-server)
- [5. MySQL στο cloud](#5-mysql-στο-cloud)

---

## 1. Windows, χωρίς δικαιώματα διαχειριστή (ZIP)

Ο τρόπος αυτός δουλεύει και στους υπολογιστές του εργαστηρίου, γιατί δεν θέλει εγκατάσταση.

1. Από το <https://dev.mysql.com/downloads/mysql/> επιλέξτε **MySQL Community Server 8.4 LTS**, λειτουργικό
   **Microsoft Windows**, και κατεβάστε το **Windows (x86, 64-bit), ZIP Archive** (όχι το MSI installer).
   Στη σελίδα που ζητά login, πατήστε **«No thanks, just start my download»**.
2. Αποσυμπιέστε το σε έναν φάκελο, π.χ. `C:\mysql` (ή σε ένα USB stick). Μέσα υπάρχει ο φάκελος `bin`.
3. Ανοίξτε ένα **Command Prompt** στον φάκελο `bin` και τρέξτε **μία φορά**:

   ```bat
   mysqld --initialize-insecure --console
   ```

   Φτιάχνει τον φάκελο `data` με τις βάσεις του server. Το `--initialize-insecure` σημαίνει ότι ο διαχειριστής
   `root` **δεν έχει κωδικό** (αποδεκτό μόνο για τοπική χρήση στο εργαστήριο).
4. Ξεκινήστε τον server:

   ```bat
   mysqld --console
   ```

   Όταν δείτε `ready for connections ... port: 3306`, ο server τρέχει. **Αφήστε αυτό το παράθυρο ανοιχτό**: αν το
   κλείσετε, σταματά και ο server. Την επόμενη φορά τρέχετε μόνο αυτή την εντολή (όχι ξανά το `--initialize`).

   Αν η θύρα 3306 είναι πιασμένη (π.χ. τρέχει ήδη άλλη MySQL στον υπολογιστή), σηκώστε τον server σε άλλη θύρα,
   π.χ. 3307:

   ```bat
   mysqld --console --port=3307
   ```

   Τότε η θύρα πρέπει να δίνεται **παντού**: στη σύνδεση `mysql -u root -P 3307 -h 127.0.0.1` (κεφαλαίο `-P`· το
   μικρό `-p` είναι ο κωδικός), στο `mysqladmin -u root -P 3307 -h 127.0.0.1 shutdown` και στα στοιχεία σύνδεσης
   της Flask εφαρμογής (π.χ. `mysql+pymysql://user:pass@127.0.0.1:3307/dbname`).
5. Ανοίξτε ένα **δεύτερο** Command Prompt στον ίδιο φάκελο `bin` και συνδεθείτε ως `root`:

   ```bat
   mysql -u root
   ```

   Βλέπετε την προτροπή `mysql>`. Εδώ γράφουμε εντολές SQL (δημιουργία βάσης, χρήστη, πινάκων κ.λπ.).

> **Από την αρχή, με καθαρά δεδομένα:** όλες οι βάσεις, οι χρήστες και τα δεδομένα του server βρίσκονται στον
> φάκελο `data`. Αν θέλετε να τα σβήσετε όλα (π.χ. μπερδευτήκατε με τους χρήστες ή ξεχάσατε κωδικό), σταματήστε
> πρώτα τον server ([ενότητα 4](#4-σταμάτημα-και-επανεκκίνηση-του-server)), σβήστε τον φάκελο `data` και
> ξανατρέξτε το βήμα 3 (`mysqld --initialize-insecure --console`) και μετά το βήμα 4. Από τον φάκελο `bin`:
>
> ```bat
> rmdir /s /q ..\data
> mysqld --initialize-insecure --console
> mysqld --console
> ```
>
> **Προσοχή:** η διαγραφή δεν αναιρείται. Χάνονται όλες οι βάσεις, οι χρήστες και οι εγγραφές, οπότε θα
> χρειαστεί να τα ξαναφτιάξετε. Το ίδιο ισχύει και για το archive του Linux ([ενότητα 2.1](#21-χωρίς-εγκατάσταση-archive)).

---

## 2. Linux

### 2.1 Χωρίς εγκατάσταση (archive)

Όπως και στα Windows, η MySQL μπορεί να τρέξει από ένα αρχείο που απλώς αποσυμπιέζουμε. Δεν χρειάζεται `sudo` και
δεν πειράζει τίποτα στο σύστημα: όλα μένουν μέσα σε έναν φάκελο, που τον σβήνουμε όταν δεν τον χρειαζόμαστε πια.

1. Από το <https://dev.mysql.com/downloads/mysql/> επιλέξτε **MySQL Community Server 8.4 LTS**, λειτουργικό
   **Linux - Generic**, και κατεβάστε το **Linux - Generic (glibc 2.28) (x86, 64-bit), Compressed TAR Archive**
   (`mysql-8.4.x-linux-glibc2.28-x86_64.tar.xz`). Στη σελίδα που ζητά login, πατήστε
   **«No thanks, just start my download»**.

   Υπάρχει και η έκδοση **Minimal Install**, πολύ μικρότερη, που αρκεί για το εργαστήριο. Σε υπολογιστή με
   επεξεργαστή ARM (π.χ. Raspberry Pi) διαλέξτε την έκδοση **ARM, 64-bit (aarch64)**.
2. Αποσυμπιέστε το, π.χ. στον φάκελο `~/mysql`, και πηγαίνετε στον φάκελο `bin`:

   ```bash
   mkdir -p ~/mysql
   tar -xf ~/Downloads/mysql-8.4.*-linux-glibc2.28-x86_64*.tar.xz -C ~/mysql
   cd ~/mysql/mysql-8.4.*/bin
   ```

3. Τρέξτε **μία φορά**:

   ```bash
   ./mysqld --initialize-insecure --console
   ```

   Όπως και στα Windows, φτιάχνει τον φάκελο `data` (δίπλα στο `bin`) και ο `root` **δεν έχει κωδικό**.
4. Ξεκινήστε τον server:

   ```bash
   ./mysqld --console
   ```

   Όταν δείτε `ready for connections ... port: 3306`, ο server τρέχει. **Αφήστε αυτό το terminal ανοιχτό.** Την
   επόμενη φορά τρέχετε μόνο αυτή την εντολή, από τον ίδιο φάκελο. Για άλλη θύρα: `./mysqld --console --port=3307`
   (δείτε τη σημείωση για τη θύρα στην [ενότητα 1](#1-windows-χωρίς-δικαιώματα-διαχειριστή-zip)).
5. Σε **δεύτερο** terminal, στον ίδιο φάκελο `bin`, συνδεθείτε ως `root`:

   ```bash
   ./mysql -u root -h 127.0.0.1
   ```

   Βλέπετε την προτροπή `mysql>`.

Για να ξεκινήσετε από την αρχή με καθαρά δεδομένα: σταματήστε τον server
([ενότητα 4](#4-σταμάτημα-και-επανεκκίνηση-του-server)) και, από τον φάκελο `bin`:

```bash
rm -rf ../data
./mysqld --initialize-insecure --console
./mysqld --console
```

> **`error while loading shared libraries: libaio.so.1`:** ο `mysqld` χρειάζεται τη βιβλιοθήκη `libaio`, που σε
> κάποιες διανομές δεν είναι εγκατεστημένη. Εγκαταστήστε την (θέλει `sudo`): `sudo apt install libaio1` σε
> Debian/Ubuntu έως 22.04, `sudo apt install libaio1t64` σε Ubuntu 24.04 και νεότερα. Στο Ubuntu 24.04 το πακέτο
> δίνει το αρχείο με άλλο όνομα, οπότε φτιάξτε και ένα link:
> `sudo ln -s /usr/lib/x86_64-linux-gnu/libaio.so.1t64 /usr/lib/x86_64-linux-gnu/libaio.so.1`.
> Σε Fedora: `sudo dnf install libaio`.

> **Ο server διαβάζει ρυθμίσεις άλλης MySQL:** αν στον υπολογιστή υπάρχει ήδη MySQL ή MariaDB, ο `mysqld` μπορεί
> να διαβάσει το `/etc/my.cnf` ή το `/etc/mysql/my.cnf` της και να ψάξει τα δεδομένα αλλού. Δώστε τότε
> **πρώτο** όρισμα το `--no-defaults`: `./mysqld --no-defaults --initialize-insecure --console` και
> `./mysqld --no-defaults --console`.

### 2.2 Εγκατάσταση με apt (με δικαιώματα διαχειριστή)

Αν έχετε δικό σας υπολογιστή με Debian/Ubuntu και θέλετε η MySQL να τρέχει ως υπηρεσία του συστήματος:

```bash
sudo apt install mysql-server
sudo systemctl start mysql
sudo mysql            # σύνδεση ως root (με τον κωδικό του sudo)
```

> **`Can't connect to local MySQL server through socket '/run/mysqld/mysqld.sock'`:** στο Linux, το `mysql` χωρίς
> `-h` δεν συνδέεται μέσω δικτύου αλλά μέσω ενός αρχείου socket. Ο server του archive φτιάχνει το socket στο
> `/tmp/mysql.sock`, ενώ το `mysql` της διανομής το ψάχνει αλλού. Συνδεθείτε μέσω TCP με
> **`mysql -u root -h 127.0.0.1`** (ή με `--socket=/tmp/mysql.sock`, ή με το `./mysql` του φακέλου `bin` του archive).
>
> Το ίδιο ισχύει και για την Python: κάποιοι drivers (π.χ. το `mysqlclient`) με host `localhost` ψάχνουν socket.
> Στη Flask εφαρμογή δίνετε λοιπόν πάντα host **`127.0.0.1`**, ώστε η σύνδεση να γίνεται μέσω TCP στη θύρα 3306.

---

## 3. Docker

Αν έχετε Docker:

```bash
docker run --name flask-mysql -e MYSQL_ROOT_PASSWORD=root -p 3306:3306 -d mysql:8.4
docker exec -it flask-mysql mysql -u root -p     # κωδικός: root
```

---

## 4. Σταμάτημα και επανεκκίνηση του server

Ο server σταματά **κανονικά** (αφού γράψει στον δίσκο ό,τι έχει στη μνήμη) με την εντολή SQL `SHUTDOWN`, από μια
σύνδεση ως `root`:

```bash
mysql -u root -h 127.0.0.1 -e "SHUTDOWN;"
```

ή, ισοδύναμα, με το `mysqladmin` (βρίσκεται κι αυτό στον φάκελο `bin`):

```bash
mysqladmin -u root -h 127.0.0.1 shutdown
```

Στα Windows, από τον φάκελο `bin`: `mysqladmin -u root shutdown`.

Το παράθυρο του `mysqld --console` επιστρέφει στην προτροπή. Για να ξεκινήσει ξανά ο server, τρέχετε πάλι
**μόνο** το `mysqld --console` (όχι το `--initialize-insecure`: αυτό γίνεται μία φορά). Οι βάσεις και τα δεδομένα
μένουν στον φάκελο `data`.

| Εγκατάσταση          | Σταμάτημα                                  | Εκκίνηση                          |
|----------------------|--------------------------------------------|-----------------------------------|
| ZIP (Windows)        | `mysqladmin -u root -h 127.0.0.1 shutdown` | `mysqld --console` στο `bin`      |
| Archive (Linux)      | `./mysqladmin -u root -h 127.0.0.1 shutdown` | `./mysqld --console` στο `bin`  |
| Linux (apt)          | `sudo systemctl stop mysql`                | `sudo systemctl start mysql`      |
| Docker               | `docker stop flask-mysql`                  | `docker start flask-mysql`        |

> **Ctrl+C** στο παράθυρο του server συχνά **δεν** τον σταματά στο Linux, γιατί ο `mysqld` κατά κανόνα αγνοεί αυτό το
> σήμα (SIGINT). Εναλλακτικά, ένα `kill <PID>` (SIGTERM) τον κλείνει κι αυτό κανονικά. **Ποτέ** `kill -9`: κόβει
> τον server απότομα, χωρίς να προλάβει να γράψει στον δίσκο.

---

## 5. MySQL στο cloud

Υπάρχουν δωρεάν MySQL βάσεις, π.χ. στο <https://console.clever-cloud.com/> ή στο <https://tidbcloud.com/> (το TiDB
είναι συμβατό με τη MySQL). Εκεί η βάση και ο χρήστης φτιάχνονται από τη σελίδα τους, και σας δίνουν host, θύρα,
όνομα βάσης, χρήστη και κωδικό. Αυτά τα βάζετε στα στοιχεία σύνδεσης της Flask εφαρμογής στη θέση των
`127.0.0.1`, `3306` κ.λπ. Οι βάσεις στο cloud συνήθως **απαιτούν SSL/TLS**, οπότε πρέπει να το ενεργοποιήσετε και
στη σύνδεση από την Python.
