---
marp: true
theme: default
size: 16:9
paginate: true
title: Web και Flask
style: |
  section {
    font-size: 26px;
    padding: 50px 60px;
  }
  section h1 { color: #e8590c; }
  section h2 { color: #e8590c; font-size: 1.5em; margin-bottom: 0.4em; }
  section.lead { justify-content: center; text-align: center; }
  section.lead h1 { font-size: 2.4em; }
  section.small { font-size: 21px; }
  section.smaller { font-size: 18px; }
  section table { font-size: 0.85em; }
  section pre { font-size: 0.72em; }
  section img[alt~="center"] { display: block; margin: 0 auto; }
  section blockquote { font-size: 0.85em; }
---

<!-- _class: lead -->
<!-- _paginate: false -->

# Web και Flask

Πώς δουλεύει το web · Python web εφαρμογές με Flask

---

## Περιεχόμενα

**Μέρος Α: Πώς δουλεύει το web**

- Internet, client-server, επίπεδα πρωτοκόλλων, ports, sockets
- DNS, ARP, URI/URL, ανατομία ενός URL
- HTTP: proxies, load balancers, μέθοδοι, δομή μηνυμάτων, status codes, headers, cookies, caching
- HTTP/2 και HTTP/3, κωδικοποιήσεις, MIME types, JSON

**Μέρος Β: Python web εφαρμογές με Flask**

- Dependencies, pip, virtual environments
- Flask, WSGI, αρχιτεκτονική σε παραγωγή, routing, templates
- Ένα request από άκρη σε άκρη

---

<!-- _class: lead -->

# Μέρος Α

Πώς δουλεύει το web

---

## Internet

![bg right:50% fit](images/web-flask/01-internet.svg)

Ένα **δίκτυο υπολογιστών** είναι ένα σύνολο από υπολογιστές που συνδέονται ώστε να ανταλλάσσουν δεδομένα (κείμενο, εικόνες, βίντεο).

Το **Διαδίκτυο (internet)** είναι ένα *παγκόσμιο δίκτυο τηλεπικοινωνιών που συνδέει δίκτυα μεταξύ τους*: ένα «δίκτυο από δίκτυα».

Οι υπολογιστές συνδέονται με καλώδια (χαλκός, οπτικές ίνες) ή ασύρματα (Wi-Fi, κινητή τηλεφωνία, δορυφόροι).

---

## Συστατικά του internet

![center h:430](images/web-flask/02-components.svg)

Τα δεδομένα ταξιδεύουν σε **πακέτα**, που μπορεί να ακολουθήσουν διαφορετικές διαδρομές και συναρμολογούνται ξανά στον προορισμό.

---

## Το μοντέλο client-server

![bg right:45% fit](images/web-flask/03-client-server.svg)

- **Client**: η εφαρμογή στον υπολογιστή του χρήστη. Έχει το **user interface** και μπορεί να χρησιμοποιεί πόρους του μηχανήματος (μνήμη, τοπική αποθήκευση).
- **Server**: **δέχεται requests** από πολλούς clients και περιέχει τη λογική για να στείλει πίσω τα σωστά δεδομένα. Έχει συνήθως ένα **API** και μια **βάση δεδομένων**.
- Ο client **ξεκινά** πάντα την επικοινωνία. Ο server **περιμένει**.

---

## Επίπεδα: OSI και TCP/IP

![bg right:35% fit](images/web-flask/04-layers.svg)

Η επικοινωνία χωρίζεται σε **επίπεδα (layers)**. Κάθε επίπεδο χρησιμοποιεί τις υπηρεσίες του από κάτω, χωρίς να ξέρει τις λεπτομέρειές του.

- Το μοντέλο **OSI** έχει 7 επίπεδα: είναι το θεωρητικό μοντέλο αναφοράς.
- Το μοντέλο **TCP/IP** έχει 4: είναι αυτό που τρέχει στην πράξη στο internet.

Κατεβαίνοντας, κάθε επίπεδο «τυλίγει» τα δεδομένα του από πάνω με το δικό του header (**encapsulation**). Στον παραλήπτη, κάθε επίπεδο αφαιρεί το δικό του, ανεβαίνοντας.

---

## Τα επίπεδα του TCP/IP

| Επίπεδο TCP/IP | Επίπεδα OSI | Τι κάνει | Διεύθυνση | Πρωτόκολλα |
|----------------|-------------|----------|-----------|------------|
| Application    | 7, 6, 5 | το «νόημα» της επικοινωνίας | URL, όνομα host | HTTP, DNS, SSH, SMTP |
| Transport      | 4 | σύνδεση μεταξύ **διεργασιών**, αξιοπιστία ή ταχύτητα | **port** | TCP, UDP |
| Internet       | 3 | δρομολόγηση πακέτων από υπολογιστή σε υπολογιστή | **IP** | IP, ICMP |
| Network Access | 2, 1 | μετάδοση στο φυσικό μέσο, στο τοπικό δίκτυο | **MAC** | Ethernet, Wi-Fi, ARP |

- **TCP**: αξιόπιστο. Όλα τα δεδομένα φτάνουν, με τη σωστή σειρά (web, email, SSH, βάσεις).
- **UDP**: γρήγορο, χωρίς εγγυήσεις (DNS, βίντεο, παιχνίδια, HTTP/3).

---

## Ports

![center h:400](images/web-flask/05-ports.svg)

Ένας server προσφέρει **πολλές εφαρμογές** στην ίδια IP. Η **θύρα (port)** λέει στο λειτουργικό σύστημα **σε ποια διεργασία** να παραδώσει τα δεδομένα. Οι ports ανήκουν στο επίπεδο **transport** (TCP, UDP).

---

## Εύρη θυρών

| Εύρος         | Όνομα                         | Παραδείγματα |
|---------------|-------------------------------|--------------|
| 0 – 1023      | system ή **well-known** ports | 22 SSH, 25 SMTP, 53 DNS, 80 HTTP, 443 HTTPS |
| 1024 – 49151  | user ή **registered** ports   | 3306 MySQL, 5432 PostgreSQL, 5000 Flask (dev), 8080 |
| 49152 – 65535 | dynamic ή **ephemeral** ports | δίνονται προσωρινά στους clients |

- Στο Linux, οι θύρες κάτω από 1024 θέλουν δικαιώματα διαχειριστή. Γι' αυτό ο development server του Flask ακούει στη **5000**.
- Ποιος ακούει σε ποια θύρα: `ss -tlnp` (Linux), `netstat -ano` (Windows).

<https://www.cloudflare.com/learning/network-layer/what-is-a-computer-port/>

---

## Sockets

![bg right:42% fit](images/web-flask/06-sockets.svg)

Το **socket** είναι το «άκρο» μιας σύνδεσης: **IP + port + πρωτόκολλο**.

- Ο **server** φτιάχνει ένα socket που **ακούει** σε μια θύρα: `socket()`, `bind()`, `listen()`, `accept()`.
- Ο **client** φτιάχνει ένα socket που **συνδέεται** σε αυτό: `socket()`, `connect()`.
- Μετά, και οι δύο **στέλνουν** και **διαβάζουν** (`send`/`recv`) και στο τέλος κλείνουν (`close`).

---

## Ένας server με sockets σε Python

```python
import socket

with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as srv:   # TCP socket
    srv.bind(('127.0.0.1', 8000))
    srv.listen()
    conn, addr = srv.accept()            # περιμένει έναν client
    with conn:
        request = conn.recv(1024)
        print(addr, request.decode())
        conn.sendall(b'HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\n\r\nHello from a socket!')
```

Τρέξτε το και ανοίξτε το <http://127.0.0.1:8000>: στο terminal φαίνεται το **HTTP request** που έστειλε ο browser.

Ο development server του Flask είναι, σε τελική ανάλυση, κάτι τέτοιο: πολύ πιο ολοκληρωμένο, αλλά με την ίδια ιδέα.

---

## Η θύρα του client

![center h:390](images/web-flask/07-ephemeral-port.svg)

Τη θύρα του **client** τη διαλέγει **το λειτουργικό σύστημα του client**, από τις ephemeral ports, και ισχύει όσο κρατά η σύνδεση. Μια σύνδεση ορίζεται μοναδικά από την τετράδα **(IP client, port client, IP server, port server)**.

---

## DNS

![bg right:58% fit](images/web-flask/08-dns.svg)

Οι άνθρωποι θυμούνται **ονόματα** (`www.hua.gr`), οι υπολογιστές συνδέονται σε **IP**.

Το **DNS (Domain Name System)** είναι ο «τηλεφωνικός κατάλογος» που μεταφράζει το ένα στο άλλο.

Είναι **ιεραρχικό** και **κατανεμημένο**: κανένας server δεν ξέρει όλα τα ονόματα. Οι απαντήσεις κρατιούνται σε **cache** για λίγο (TTL).

---

## DNS στην πράξη

- Οι **root servers**: <https://root-servers.org/>
- Ποιον DNS server χρησιμοποιώ:
  - Linux: `resolvectl status` ή `nmcli device show`
  - Windows: `ipconfig /all`
- Ερώτημα DNS «με το χέρι»: `nslookup www.hua.gr` ή `dig www.hua.gr`
- Το αρχείο **hosts** έχει προτεραιότητα έναντι του DNS: εκεί είναι το `127.0.0.1 localhost`.
  - Linux/macOS: `/etc/hosts`
  - Windows: `C:\Windows\System32\drivers\etc\hosts`

<https://www.informationisbeautifulawards.com/showcase/592-how-the-internet-works>

---

<!-- _class: small -->

## ARP

![bg right:55% fit](images/web-flask/09-arp.svg)

Μέσα στο **τοπικό δίκτυο** τα πακέτα πηγαίνουν σε **MAC address**, τη «φυσική» διεύθυνση της κάρτας δικτύου.

Το **ARP (Address Resolution Protocol)** βρίσκει ποια MAC έχει μια IP, με **broadcast**: ρωτά *όλους* και απαντά μόνο ο σωστός.

Το κάνει και ο **router** στο τελευταίο βήμα: βρίσκει τη MAC του server από την IP του. Οι IP μένουν ίδιες σε όλη τη διαδρομή, οι MAC αλλάζουν σε κάθε hop.

Στο **IPv6** δεν υπάρχει ARP: τη δουλειά την κάνει το **NDP** (Neighbor Discovery, πάνω σε ICMPv6), με multicast αντί για broadcast.

Ο πίνακας γειτόνων: `ip neigh` (Linux), `arp -a` (Windows).

---

## Flat naming με broadcasting

Αναμεταδίδεται ένα αναγνωριστικό και ζητείται από την οντότητα να επιστρέψει τη διεύθυνσή της. Το ARP είναι το κλασικό παράδειγμα: *«ποιος έχει αυτή την IP;»*

Απλό, αλλά:

- **δεν κλιμακώνεται** σε μεγάλα δίκτυα,
- **πλημμυρίζει** το δίκτυο με broadcast μηνύματα,
- απαιτεί **όλοι** να ακούν όλα τα ερωτήματα.

Γι' αυτό μένει μέσα στο τοπικό δίκτυο. Για προορισμούς εκτός δικτύου, το πακέτο πάει στη MAC του **router (gateway)**, και από εκεί δρομολογείται με βάση την IP.

<https://www.networkacademy.io/ccna/ethernet/what-is-arp>

---

## URI, URL, URN

![bg right:50% fit](images/web-flask/10-uri-url-urn.svg)

- **URI**: οποιοδήποτε αναγνωριστικό ενός πόρου.
- **URN**: όνομα σε ένα namespace, π.χ. το ISBN ενός βιβλίου. Δεν λέει πού θα το βρεις.
- **URL**: λέει και **πώς** να φτάσεις στον πόρο, με το *scheme*: `https`, `ftp`, `mailto`.

**Κάθε URL είναι URI, αλλά δεν είναι κάθε URI ένα URL.**

<https://danielmiessler.com/study/difference-between-uri-url/>

---

## Ανατομία ενός URL

```
https://www.example.co.uk:443/blog/article/search?docid=720&hl=en#dayone
└─┬─┘   └┬┘ └──┬──┘ └─┬─┘ └┬┘ └────────┬────────┘ └──────┬──────┘ └──┬──┘
scheme  sub- domain  TLD  port       path            query string  fragment
        domain
```

![center w:1150](images/web-flask/11-url-anatomy.svg)

---

<!-- _class: small -->

## Τα μέρη ενός URL

| Μέρος       | Τι είναι | Πηγαίνει στον server; |
|-------------|----------|-----------------------|
| scheme      | πρωτόκολλο (`http`, `https`) | καθορίζει πώς θα γίνει η σύνδεση |
| host        | subdomain + domain + top level domain, γίνεται IP με DNS | ναι (header `Host`) |
| port        | αν λείπει: 80 για `http`, 443 για `https` | καθορίζει τη σύνδεση |
| path        | ποιος πόρος στον server | ναι |
| query string| παράμετροι `κλειδί=τιμή`, χωρισμένες με `&`, μετά το `?` | ναι |
| fragment    | σημείο (anchor) μέσα στη σελίδα | **όχι**, το χρησιμοποιεί μόνο ο browser |

Στο Flask:

- το **path** το ταιριάζει ο router (`@app.route('/blog/<name>')`),
- το **query string** το διαβάζουμε με `request.args.get('docid')`.

---

## Από το URL στο αρχείο

![bg right:50% fit](images/web-flask/12-url-to-file.svg)

1. Ο browser «σπάει» το URL στα μέρη του.
2. Το **DNS** δίνει την IP του host.
3. Η IP οδηγεί, μέσω δρομολόγησης (και ARP στο τελευταίο βήμα), στην κάρτα δικτύου του server.
4. Η **θύρα** οδηγεί στο **socket** της σωστής διεργασίας: του web server.
5. Το **path** λέει στον web server ποιον πόρο θέλουμε.

---

## HTTP: HyperText Transfer Protocol

![bg right:45% fit](images/web-flask/13-http-stack.svg)

Το πρωτόκολλο με το οποίο ο browser φέρνει πόρους, όπως έγγραφα HTML. Είναι η βάση κάθε ανταλλαγής δεδομένων στο web.

Πρωτόκολλο **client-server**: τα requests τα ξεκινά ο παραλήπτης, συνήθως ο browser.

Μια σελίδα **συναρμολογείται** από πολλά επιμέρους requests: HTML, CSS, εικόνες, scripts, βίντεο.

<https://developer.mozilla.org/en-US/docs/Web/HTTP/Overview>

---

<!-- _class: small -->

## Χαρακτηριστικά του HTTP

- **Stateless**: κάθε request είναι **ανεξάρτητο**. Ο server δεν «θυμάται» τα προηγούμενα requests του ίδιου client. Ό,τι χρειάζεται να θυμάται (π.χ. ότι ο χρήστης έχει κάνει login) το «κουβαλάνε» τα **cookies** ή τα **tokens** που στέλνει ο client σε κάθε request.
- **Πάνω από αξιόπιστη σύνδεση**: το HTTP/1.1 και το HTTP/2 τρέχουν πάνω από **TCP**, που εγγυάται ότι τα δεδομένα φτάνουν όλα και με τη σωστή σειρά. Το HTTP/3 τρέχει πάνω από QUIC/UDP.
- **Media independent**: μεταφέρει **οποιοδήποτε** είδος περιεχομένου (HTML, JSON, εικόνες, βίντεο), αρκεί client και server να συμφωνούν στον τύπο του (header `Content-Type`).
- **Request → response**: ο client στέλνει ένα request και περιμένει **ένα** response. Ο server δεν στέλνει τίποτα αν δεν του ζητηθεί.
  - Στο HTTP/1.0 η σύνδεση TCP έκλεινε μετά από κάθε response.
  - Από το HTTP/1.1 μένει ανοιχτή για επόμενα requests (**persistent connection**), αλλά κάθε request παραμένει ανεξάρτητο.

---

## Ποιοι συμμετέχουν

- **Client (user agent)**: συνήθως ο browser. Φέρνει πρώτα το HTML, το αναλύει και κάνει **επιπλέον requests** για CSS, scripts και εικόνες.
- **Proxies**: υπολογιστές ανάμεσα σε client και server που **προωθούν** τα HTTP μηνύματα. Πολλοί ακόμα ενδιάμεσοι (routers, switches) δουλεύουν σε χαμηλότερα επίπεδα. Proxies λέμε όσους δουλεύουν στο επίπεδο **εφαρμογής**.
- **Web server**: απαντά στα requests. Μπορεί να φαίνεται σαν ένα μηχάνημα, αλλά συχνά είναι **πολλοί servers** που μοιράζονται το φορτίο και ρωτούν άλλους (βάσεις, υπηρεσίες) για να φτιάξουν την απάντηση.

---

## Forward και reverse proxy

![center w:1150](images/web-flask/14-proxies.svg)

---

<!-- _class: small -->

## Forward και reverse proxy

| | Forward proxy | Reverse proxy |
|-|---------------|---------------|
| Πού βρίσκεται | ανάμεσα στους **χρήστες** και το internet | ανάμεσα στο internet και τους **servers** |
| Για λογαριασμό ποιου | των clients | των servers |
| Ποιον «κρύβει» | τον client: ο server βλέπει την IP του proxy | τον server: ο client βλέπει μόνο τον proxy |
| Χρήσεις | ιδιωτικότητα, παράκαμψη περιορισμών, caching, έλεγχος κίνησης | load balancing, caching, **SSL termination**, προστασία των servers |
| Παράδειγμα | ο proxy μιας εταιρείας ή σχολής | ο **Nginx** μπροστά από μια Flask εφαρμογή |

<https://miuv.blog/2022/09/15/network-proxy-proxying-at-different-tcp-ip-model-levels/>

---

## Load balancers

![bg right:50% fit](images/web-flask/15-load-balancer.svg)

Ένας **load balancer** (συνήθως ένας reverse proxy) **μοιράζει** τα εισερχόμενα requests σε πολλούς servers, ώστε κανένας να μη φορτωθεί υπερβολικά. Αν ένας server πέσει, τα requests πάνε στους υπόλοιπους.

Συνηθισμένοι αλγόριθμοι:

- **round robin**: με τη σειρά,
- **least connections**: σε όποιον έχει τις λιγότερες ενεργές συνδέσεις,
- **IP hash**: ο ίδιος client πάντα στον ίδιο server.

---

<!-- _class: small -->

## HTTP methods

| Μέθοδος   | Τι κάνει | Body | Safe | Idempotent |
|-----------|----------|:----:|:----:|:----------:|
| `GET`     | φέρνει έναν πόρο (κάθε server HTTP/1.1 πρέπει να την υποστηρίζει) | όχι | ✓ | ✓ |
| `HEAD`    | όπως το GET, αλλά φέρνει **μόνο τα headers** | όχι | ✓ | ✓ |
| `POST`    | στέλνει δεδομένα για **επεξεργασία** (μια φόρμα, μια νέα εγγραφή) | ναι | ✗ | ✗ |
| `PUT`     | **αποθηκεύει/αντικαθιστά** ολόκληρο έναν πόρο: το «αντίστροφο» του GET | ναι | ✗ | ✓ |
| `PATCH`   | **τροποποιεί μέρος** ενός πόρου | ναι | ✗ | ✗ |
| `DELETE`  | **σβήνει** έναν πόρο | συνήθως όχι | ✗ | ✓ |
| `OPTIONS` | ποιες μεθόδους και δυνατότητες υποστηρίζει ο server | όχι | ✓ | ✓ |
| `TRACE`   | ο server επιστρέφει το request όπως το έλαβε (διάγνωση) | όχι | ✓ | ✓ |

- **Safe**: δεν αλλάζει τίποτα στον server. Browsers, μηχανές αναζήτησης και caches το επαναλαμβάνουν άφοβα.
- **Idempotent**: αν σταλεί πολλές φορές, το αποτέλεσμα στον server είναι ίδιο με μία φορά.

Ένα `GET` **δεν πρέπει** ποτέ να αλλάζει δεδομένα (π.χ. ένα link `/delete/5`). Γι' αυτό στο Flask οι φόρμες γίνονται με `POST`.

---

## Η δομή ενός HTTP μηνύματος

![center w:1150](images/web-flask/30-http-message.svg)

Request και response έχουν **την ίδια δομή**. Αλλάζει μόνο η πρώτη γραμμή: το request λέει **τι θέλουμε** (μέθοδος και path), το response λέει **τι έγινε** (status code). Κάθε γραμμή τελειώνει με `\r\n` (CRLF).

---

<!-- _class: small -->

## Ένα πραγματικό request και response

```
GET / HTTP/1.1                  ← μέθοδος, path, έκδοση πρωτοκόλλου
Host: developer.mozilla.org     ┐
Accept-Language: el             ┘ headers
                                ← κενή γραμμή: τέλος των headers (στο POST ακολουθεί το body)
```

```
HTTP/1.1 200 OK                 ← έκδοση, status code, status message
Date: Sat, 09 Oct 2010 14:28:02 GMT
Server: Apache
Last-Modified: Tue, 01 Dec 2009 20:18:22 GMT
ETag: "51142bc1-7449-479b075b2891b"
Content-Length: 29769
Content-Type: text/html         ← τι είδους είναι το body
                                ← κενή γραμμή
<!DOCTYPE html> ...             ← body
```

---

## Μια σελίδα = πολλά requests

![bg right:55% fit](images/web-flask/16-request-response.svg)

1. Ο browser ζητά το HTML.
2. Το διαβάζει και βρίσκει CSS, εικόνες, scripts.
3. Κάνει ένα **νέο request** για το καθένα.
4. Κάποια μπορεί να αποτύχουν (π.χ. `404` για το `favicon.ico`) χωρίς να χαλάσει η σελίδα.

Όλα αυτά φαίνονται στα **developer tools** του browser (F12 → **Network**).

---

## Status codes

| Κατηγορία | Σημασία | Συνηθισμένα |
|-----------|---------|-------------|
| **1xx** | informational: «συνέχισε» | `101 Switching Protocols` |
| **2xx** | **επιτυχία** | `200 OK`, `201 Created`, `204 No Content` |
| **3xx** | **ανακατεύθυνση**: ο πόρος είναι αλλού | `301 Moved Permanently`, `302 Found`, `304 Not Modified` |
| **4xx** | **λάθος του client** | `400 Bad Request`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `405 Method Not Allowed` |
| **5xx** | **λάθος του server** | `500 Internal Server Error`, `502 Bad Gateway`, `503 Service Unavailable` |

Στο Flask: το `redirect()` στέλνει `302`, ένα URL χωρίς route δίνει `404`, ένα `POST` σε route μόνο για `GET` δίνει `405`, και μια exception στον κώδικά μας δίνει `500`.

<https://developer.mozilla.org/en-US/docs/Web/HTTP/Status>

---

<!-- _class: small -->

## Ένα request «με το χέρι»

Το HTTP/1.x είναι **κείμενο**: μπορούμε να το γράψουμε μόνοι μας πάνω σε μια σύνδεση TCP.

```
$ telnet example.com 80          # ή: nc example.com 80
Connected to example.com.
GET / HTTP/1.1
Host: example.com
                                 ← (πατάμε Enter σε κενή γραμμή)
HTTP/1.1 200 OK
Content-Type: text/html; charset=UTF-8
Content-Length: 1256

<!doctype html>
<html> ...
```

Πιο εύκολα, με το `curl` (υπάρχει σε Linux, macOS και Windows 10+). Το `-v` δείχνει ό,τι στέλνει (`>`) και παίρνει (`<`):

```bash
curl -v http://localhost:5000/
curl -i -X POST -d "name=maria" http://localhost:5000/name
```

---

<!-- _class: small -->

## Ένα POST με body

Όταν ο χρήστης υποβάλλει μια φόρμα, ο browser στέλνει τα πεδία της στο **body**:

```
POST /users HTTP/1.1
Host: localhost:5000
Content-Type: application/x-www-form-urlencoded    ← πώς είναι γραμμένο το body
Content-Length: 27                                 ← πόσα bytes είναι

name=maria&email=m%40hua.gr                        ← το body (το @ γίνεται %40)
```

```
HTTP/1.1 302 Found
Location: /users                                   ← «πήγαινε εδώ», με GET
```

- Για φόρμες με αρχεία ο browser στέλνει `multipart/form-data`. Τα APIs στέλνουν συνήθως `application/json`.
- **Post/Redirect/Get**: μετά από ένα επιτυχημένο `POST` απαντάμε με redirect σε μια σελίδα `GET`. Έτσι ένα refresh δεν ξαναστέλνει τη φόρμα (και δεν φτιάχνει δεύτερη εγγραφή).

---

## Headers: τα βασικά

- Κάθε header είναι μια γραμμή `Όνομα: τιμή`. Τα ονόματα δεν κάνουν διάκριση πεζών-κεφαλαίων (`Content-Type` = `content-type`). Στο HTTP/2 και στο HTTP/3 γράφονται πάντα με πεζά.
- Είναι τα **μεταδεδομένα** του μηνύματος: τι είναι το body, ποιος το στέλνει, τι δέχεται ο client, για πόσο μπορεί να μείνει σε cache.
- **Request headers** περιγράφουν τον client και αυτό που ζητά, **response headers** τον server και την απάντηση. Όσα περιγράφουν το **body** (`Content-Type`, `Content-Length`, `Content-Encoding`) μπαίνουν και στα δύο.
- Όποιος λαμβάνει ένα header που δεν καταλαβαίνει, το **αγνοεί**. Έτσι μπορούμε να ορίσουμε και δικά μας. Παλιότερα είχαν πρόθεμα `X-` (π.χ. `X-Request-ID`), κάτι που πλέον δεν συνιστάται.

Τα βλέπουμε στα developer tools (F12 → **Network** → ένα request → **Headers**) ή με `curl -v`.

---

<!-- _class: smaller -->

## Request headers

| Header | Τι λέει | Παράδειγμα |
|--------|---------|------------|
| `Host` | το domain του server (και η θύρα, αν δεν είναι η προεπιλογή) | `Host: hua.gr:8080` |
| `Accept` | τι τύπους περιεχομένου δέχεται ο client | `Accept: application/json` |
| `Accept-Charset` | ποια κωδικοποίηση χαρακτήρων | `Accept-Charset: utf-8` |
| `Accept-Encoding` | ποιες συμπιέσεις | `Accept-Encoding: gzip, deflate` |
| `Accept-Language` | ποιες γλώσσες | `Accept-Language: el, en-US` |
| `Authorization` | στοιχεία πιστοποίησης (Basic, Bearer, Digest) | `Authorization: Bearer eyJhbGci...` |
| `Cookie` | τα cookies που έχει αποθηκεύσει ο browser για το site | `Cookie: session=abc123` |
| `Content-Type` | ο τύπος του body του request (σε POST/PUT) | `Content-Type: application/x-www-form-urlencoded` |
| `Referer` | από ποια σελίδα ήρθαμε (το ένα `r` είναι ορθογραφικό λάθος του προτύπου που έμεινε) | `Referer: https://www.google.com/` |
| `User-Agent` | ποιο πρόγραμμα κάνει το request | `User-Agent: Mozilla/5.0 (X11; Linux x86_64) ...` |
| `If-Modified-Since`, `If-None-Match` | «στείλ' το μόνο αν άλλαξε» (caching, απάντηση `304`) | `If-None-Match: "51142bc1"` |
| `Proxy-Authorization` | στοιχεία πιστοποίησης για έναν proxy | `Proxy-Authorization: Basic ...` |
| `Range` | μόνο ένα κομμάτι του πόρου (π.χ. συνέχιση ενός download) | `Range: bytes=0-1023` |

Στο Flask: `request.headers.get('User-Agent')`. Περισσότερα: <https://flaviocopes.com/http-request-headers/>

---

<!-- _class: small -->

## Response headers

| Header | Τι λέει | Παράδειγμα |
|--------|---------|------------|
| `Content-Type` | ο τύπος (MIME type) του body | `Content-Type: text/html; charset=utf-8` |
| `Content-Length` | το μέγεθος του body σε bytes | `Content-Length: 29769` |
| `Content-Encoding` | συμπίεση που εφαρμόστηκε στο body | `Content-Encoding: gzip` |
| `Cache-Control` | κανόνες για όλες τις caches στη διαδρομή | `Cache-Control: public, max-age=300` |
| `Location` | πού να πάει ο browser (με τα `3xx` και το `201`) | `Location: /hello/maria` |
| `Set-Cookie` | αποθήκευσε αυτό το cookie και στείλ' το στο εξής | `Set-Cookie: session=abc123; HttpOnly; Secure` |
| `ETag`, `Last-Modified` | η «έκδοση» του πόρου, για τα `If-...` του client | `ETag: "51142bc1"` |
| `Server` | το λογισμικό του server | `Server: nginx` |

---

## Content negotiation

Ο client λέει τι **προτιμά**, ο server διαλέγει και λέει τι **έστειλε**:

| Ο client ζητά | Ο server απαντά | Για |
|---------------|-----------------|-----|
| `Accept: application/json` | `Content-Type: application/json` | μορφή |
| `Accept-Language: el, en;q=0.8` | `Content-Language: el` | γλώσσα |
| `Accept-Encoding: gzip, br` | `Content-Encoding: gzip` | συμπίεση |

- Το `q` είναι βάρος προτίμησης από 0 έως 1 (προεπιλογή 1): εδώ «ελληνικά, αλλιώς αγγλικά».
- Αν ο server δεν έχει τίποτα από όσα δέχεται ο client, μπορεί να απαντήσει `406 Not Acceptable`. Συνήθως όμως στέλνει απλώς την προεπιλογή του.
- Το response header `Vary: Accept-Language` λέει στις caches ότι η απάντηση εξαρτάται από αυτό το header.

---

## Cookies

![bg right:50% fit](images/web-flask/31-cookies.svg)

Το HTTP είναι stateless. Τα **cookies** είναι ο τρόπος να «θυμάται» ο server ποιος είναι ο χρήστης:

1. Ο server στέλνει `Set-Cookie`.
2. Ο browser το αποθηκεύει για το συγκεκριμένο site.
3. Σε κάθε επόμενο request προς το site το στέλνει πίσω με το header `Cookie`.

Χρήσεις: **sessions** (login), προτιμήσεις (γλώσσα, θέμα), tracking.

---

<!-- _class: small -->

## Ιδιότητες των cookies

```
Set-Cookie: session=eyJ1c2Vy...; Path=/; Max-Age=3600; HttpOnly; Secure; SameSite=Lax
```

| Ιδιότητα | Τι κάνει |
|----------|----------|
| `Expires` / `Max-Age` | πότε λήγει. Χωρίς αυτά είναι **session cookie** και σβήνει όταν κλείσει ο browser |
| `Domain`, `Path` | σε ποια URLs στέλνεται |
| `Secure` | στέλνεται μόνο πάνω από HTTPS |
| `HttpOnly` | δεν το διαβάζει η JavaScript (`document.cookie`): προστασία από XSS |
| `SameSite` | αν στέλνεται και σε requests που ξεκινούν από άλλα sites (`Strict`, `Lax`, `None`): προστασία από CSRF |

Στο Flask, το `session` είναι ένα cookie **υπογεγραμμένο** με το `SECRET_KEY`: ο χρήστης μπορεί να το διαβάσει, αλλά όχι να το αλλάξει. Γι' αυτό δεν βάζουμε ποτέ κωδικούς μέσα του.

---

<!-- _class: small -->

## Caching με headers

Ο browser (και οι proxies) κρατούν αντίγραφα για να μην κατεβάζουν ξανά τα ίδια:

- `Cache-Control: max-age=3600`: για μία ώρα ο browser χρησιμοποιεί το αντίγραφο **χωρίς καν να ρωτήσει**.
- Όταν λήξει, κάνει ένα **conditional request**: «στείλ' το μόνο αν άλλαξε».

```
GET /static/style.css HTTP/1.1
If-None-Match: "51142bc1"            ← το ETag που πήρε την προηγούμενη φορά

HTTP/1.1 304 Not Modified            ← δεν άλλαξε: χωρίς body, κράτα το δικό σου
```

- `Cache-Control: no-cache`: κράτα το, αλλά **ρώτα πάντα** πριν το χρησιμοποιήσεις.
- `Cache-Control: no-store`: μην το αποθηκεύσεις καθόλου (π.χ. σελίδες με προσωπικά δεδομένα).

Το Flask στέλνει ήδη `ETag` και `Last-Modified` για τα αρχεία του `static/` και απαντά `304` όταν δεν έχουν αλλάξει.

---

## Η εξέλιξη του HTTP

![center w:1150](images/web-flask/17-http-timeline.svg)

---

## Η στοίβα κάθε έκδοσης

![center h:380](images/web-flask/18-http-versions.svg)

Η **σημασιολογία** (μέθοδοι, status codes, headers) είναι **ίδια** σε όλες τις εκδόσεις. Αλλάζει μόνο ο τρόπος που τα μηνύματα «ταξιδεύουν».

---

<!-- _class: small -->

## HTTP/2

![bg right:52% fit](images/web-flask/19-http2.svg)

- **Binary**: τα μηνύματα δεν είναι πια κείμενο, αλλά **frames** (HEADERS, DATA).
- **Multiplexing**: πολλά requests και responses ταυτόχρονα πάνω σε **μία** σύνδεση TCP, ως ανεξάρτητα **streams**.
- **Συμπίεση headers** (HPACK).
- **Server push**: ο server έστελνε CSS/εικόνες πριν τα ζητήσει ο browser. Στην πράξη δεν βοήθησε και οι browsers το έχουν καταργήσει.

<https://gcore.com/materials/what-http-2-is-and-how-it-helps-speed-up-websites/>

---

## Εργαλεία

- **Developer tools του browser** (F12 → καρτέλα **Network**): κάθε request, με μέθοδο, status, headers, χρόνους και περιεχόμενο. Το πρώτο εργαλείο που ανοίγουμε όταν κάτι δεν δουλεύει.
- **curl**: requests από το terminal (`curl -v`, `curl -i`, `curl -X POST -d ...`).
- **[Hoppscotch](https://hoppscotch.io/)**: client για HTTP/REST APIs μέσα από τον browser, χωρίς εγκατάσταση.
- **[Postman](https://www.postman.com/)**: εφαρμογή για δοκιμές και τεκμηρίωση APIs.

---

## URL encoding

Ένα URL επιτρέπεται να έχει μόνο λίγους χαρακτήρες **ASCII**. Ό,τι άλλο (κενά, ελληνικά, `&`, `?`, `/` μέσα σε τιμές) γράφεται ως `%` + τα bytes του σε δεκαεξαδικό (UTF-8). Λέγεται και **percent-encoding**.

```python
>>> from urllib.parse import quote, unquote
>>> quote('Μαρία & Γιώργος')
'%CE%9C%CE%B1%CF%81%CE%AF%CE%B1%20%26%20%CE%93%CE%B9%CF%8E%CF%81%CE%B3%CE%BF%CF%82'
>>> unquote('%CE%9C%CE%B1%CF%81%CE%AF%CE%B1')
'Μαρία'
```

- Το κενό γίνεται `%20` (ή `+` στα δεδομένα μιας φόρμας).
- Το `&` γίνεται `%26`, ώστε να μην μπερδευτεί με τον διαχωριστή του query string.

<https://www.urlencoder.org/>

---

## Base64

Αναπαριστά **οποιαδήποτε binary δεδομένα** ως κείμενο, με 64 χαρακτήρες (`A-Z`, `a-z`, `0-9`, `+`, `/`, και `=` για συμπλήρωμα). Κάθε χαρακτήρας κουβαλά **6 bits** (2⁶ = 64): **3 bytes** (24 bits) γίνονται **4 χαρακτήρες**.

![center w:1100](images/web-flask/20-base64.svg)

```python
>>> import base64
>>> base64.b64encode(b'Hi')      # 2 bytes: λείπουν bits, προστίθενται μηδενικά και ένα '='
b'SGk='
```

---

## Base64URL

- Τα `+`, `/` και `=` έχουν ειδική σημασία σε URLs και ονόματα αρχείων.
- Η παραλλαγή **base64url** αντικαθιστά `+` → `-` και `/` → `_`, και συνήθως παραλείπει το `=`.
- Χρησιμοποιείται π.χ. στα **JWT tokens**.

> **Προσοχή:** η Base64 είναι **κωδικοποίηση, όχι κρυπτογράφηση**. Το `Authorization: Basic ...` το αποκωδικοποιεί οποιοσδήποτε, γι' αυτό θέλει πάντα **HTTPS**.

<https://www.base64decode.org/>

---

<!-- _class: small -->

## MIME types

Ο **MIME type** (Multipurpose Internet Mail Extensions, RFC 6838) λέει **τι είδους** δεδομένα είναι ένα αρχείο ή ένα body, στη μορφή `τύπος/υποτύπος`. Στο HTTP τον βρίσκουμε στο header `Content-Type`.

| Κατηγορία | Παραδείγματα |
|-----------|--------------|
| text        | `text/plain`, `text/html`, `text/css`, `text/javascript` |
| image       | `image/png`, `image/jpeg`, `image/gif`, `image/svg+xml` |
| audio/video | `audio/wav`, `video/mp4`, `video/webm` |
| application | `application/json`, `application/pdf`, `application/zip`, `application/x-www-form-urlencoded` |
| multipart   | `multipart/form-data` (φόρμες με αρχεία), `multipart/byteranges` (μέρη ενός αρχείου) |
| font, model | `font/woff2`, `font/ttf`, `model/3mf` |

Ο browser **δεν** κοιτάζει την κατάληξη του URL: αποφασίζει τι θα κάνει από το `Content-Type`. Το Flask βάζει `text/html; charset=utf-8` όταν επιστρέφουμε string και `application/json` όταν επιστρέφουμε `dict`.

---

<!-- _class: small -->

## JSON

**JavaScript Object Notation**: ελαφριά μορφή κειμένου για αποθήκευση και μεταφορά δεδομένων, ανεξάρτητη από γλώσσα. Χρησιμοποιείται για **serialization**: δομές δεδομένων → κείμενο που ταξιδεύει → πάλι δομές.

```json
{
  "title": "The Cuckoo's Calling",
  "author": "Robert Galbraith",
  "detail": { "publisher": "Little Brown", "publication_year": 2013, "pages": 494 },
  "price": [
    { "type": "Hardcover", "price": 16.65 },
    { "type": "Kindle Edition", "price": 7.03 }
  ],
  "available": true,
  "isbn10": null
}
```

---

## JSON και Python

| JSON | Python |
|------|--------|
| object `{ }` | `dict` |
| array `[ ]` | `list` |
| string `"..."` (μόνο διπλά εισαγωγικά) | `str` |
| number | `int`, `float` |
| `true` / `false` / `null` | `True` / `False` / `None` |

```python
import json
data = json.loads(text)                 # JSON string → Python
text = json.dumps(data, indent=2)       # Python → JSON string

@app.route('/api/users/<int:user_id>')  # στο Flask, ένα dict γίνεται αυτόματα JSON
def api_user(user_id):
    return {'id': user_id, 'name': 'Maria'}
```

---

<!-- _class: lead -->

# Μέρος Β

Python web εφαρμογές με Flask

---

## Software dependencies

![bg right:50% fit](images/web-flask/21-dependencies.svg)

- **Direct (άμεσες)**: βιβλιοθήκες που καλεί **ο δικός μας κώδικας**.
- **Transitive (μεταβατικές)**: βιβλιοθήκες που καλούν **οι βιβλιοθήκες μας**: οι εξαρτήσεις των εξαρτήσεων.

Γράψαμε `pip install flask` και ήρθαν 7 πακέτα. Τις εξαρτήσεις ενός πακέτου τις βλέπουμε με `pip show flask` (γραμμή `Requires`).

Μια ευπάθεια ασφαλείας σε μια transitive εξάρτηση επηρεάζει κι εμάς, χωρίς να την έχουμε γράψει πουθενά.

---

## pip και PyPI

![center h:260](images/web-flask/22-pip.svg)

```bash
pip install flask               # εγκατάσταση (την τελευταία έκδοση)
pip install "flask==3.1.*"      # συγκεκριμένη έκδοση
pip list                        # τι είναι εγκατεστημένο
pip show flask                  # λεπτομέρειες και εξαρτήσεις
pip uninstall flask             # απεγκατάσταση
```

<https://realpython.com/what-is-pip/>

---

## Virtual environments

![bg right:55% fit](images/virtualenv.svg)

**Απομονωμένα περιβάλλοντα**, ένα ανά project, με την έκδοση της Python που θέλουμε και τα δικά τους dependencies.

- Η έκδοση της Python πρέπει να είναι **ήδη εγκατεστημένη**.
- Κάποια πακέτα θέλουν και **λογισμικό του λειτουργικού** (π.χ. `python3-dev` στο Ubuntu).
- **ΠΟΤΕ** δεν πειράζουμε με το χέρι τα αρχεία του φακέλου του venv.

Αναλυτικά στο [README](README.md).

---

## Η διαδικασία βήμα-βήμα

![bg right:45% fit](images/web-flask/23-venv-procedure.svg)

Σε Ubuntu, το απαραίτητο λογισμικό:

```bash
sudo apt install python3 python3-venv \
                 python3-dev python3-pip
```

Σε Windows: ο installer από το <https://www.python.org/downloads/>, και στη θέση του `python3` γράφουμε `py`.

<https://realpython.com/python-virtual-environments-a-primer/>

---

## Flask

![bg right:42% fit](images/web-flask/24-flask.svg)

- **Web application framework** γραμμένο σε Python.
- Δίνει εργαλεία για να φτιάξουμε μια web εφαρμογή: **routing**, **requests** και **responses**, **templates**, **sessions**, development server.
- Είναι **micro-framework**: μικρός πυρήνας. Ό,τι άλλο χρειαζόμαστε (φόρμες, βάση, login) το προσθέτουμε με **extensions**.
- Βασίζεται στο **Werkzeug** (WSGI, routing, HTTP) και στο **Jinja2** (template engine).

---

## WSGI

Ο **web server** (Nginx, Apache) ξέρει HTTP, αλλά όχι Python. Η εφαρμογή (Flask, Django) ξέρει Python, αλλά δεν θέλει να ασχολείται με sockets και HTTP.

Χρειάζεται ένας **μεσάζων** και ένα κοινό «συμβόλαιο»: το **WSGI (Web Server Gateway Interface)**, PEP 3333.

![center w:1150](images/web-flask/25-wsgi.svg)

---

## Μια WSGI εφαρμογή χωρίς Flask

Η εφαρμογή είναι ένα **callable**. Παίρνει τα στοιχεία του request (`environ`) και μια συνάρτηση για το status και τα headers (`start_response`), και επιστρέφει το body:

```python
def app(environ, start_response):
    path = environ['PATH_INFO']
    start_response('200 OK', [('Content-Type', 'text/plain; charset=utf-8')])
    return [f'Hello from WSGI, you asked for {path}'.encode()]
```

Το `app = Flask(__name__)` είναι ακριβώς ένα τέτοιο callable. Γι' αυτό τρέχει σε **οποιονδήποτε** WSGI server: Gunicorn, uWSGI, mod_wsgi, Waitress.

<https://medium.com/analytics-vidhya/what-is-wsgi-web-server-gateway-interface-ed2d290449e>

---

## Αρχιτεκτονική σε παραγωγή

![center w:1180](images/web-flask/26-architecture.svg)

| Ρόλος | Ανάπτυξη (στο laptop) | Παραγωγή (σε server) |
|-------|------------------------|----------------------|
| web server / reverse proxy | - | **Nginx**: HTTPS, στατικά αρχεία, load balancing |
| WSGI server | ο development server του Flask (`flask run`) | **Gunicorn** (Linux) ή **Waitress** (και Windows) |
| εφαρμογή | Flask με `--debug` | Flask **χωρίς** debug |

---

## Γιατί όχι ο development server;

Ο development server του Flask εξυπηρετεί λίγα requests, δεν είναι βελτιστοποιημένος ούτε ασφαλής. Γι' αυτό σε κάθε εκκίνηση λέει:

```
WARNING: This is a development server. Do not use it in a production deployment.
Use a production WSGI server instead.
```

Σε παραγωγή, π.χ. με 4 workers, πίσω από τον Nginx:

```bash
gunicorn -w 4 -b 127.0.0.1:8000 main:app
```

`main:app` σημαίνει: το αντικείμενο `app` μέσα στο module `main.py`.

---

## Routing

![bg right:55% fit](images/web-flask/27-routing.svg)

**Routing** είναι ο μηχανισμός που αντιστοιχίζει κάθε HTTP request (μέθοδος + path) στον **κώδικα** που το χειρίζεται.

Στον router ορίζουμε *τι γίνεται όταν ο χρήστης επισκέπτεται μια σελίδα*.

Όλους τους κανόνες τους βλέπουμε με:

```bash
flask --app main routes
```

<https://testdriven.io/blog/flask-contexts-advanced/>

---

## Η πρώτη Flask εφαρμογή

```python
from flask import Flask

app = Flask(__name__)          # το Flask object, δηλαδή η WSGI εφαρμογή


@app.route('/')                # decorator: η συνάρτηση γίνεται view function για το '/'
def hello():
    return '<h1>Hello World!</h1>'
```

```bash
flask --app main run --debug
```

- `__name__`: ειδική μεταβλητή με το **όνομα του module**. Από αυτό το Flask βρίσκει τους φακέλους `templates/` και `static/`.
- Ο decorator `@app.route` μετατρέπει μια απλή Python συνάρτηση σε **Flask view function**.

---

## Ο decorator είναι συντομογραφία

Το `@app.route` είναι συντομογραφία για το `add_url_rule`:

```python
def index():
    return '<h1>Hello World!</h1>'

app.add_url_rule('/', 'index', index)     # URL, όνομα (endpoint), συνάρτηση
```

Το **endpoint** (εδώ `'index'`, και εξ ορισμού το όνομα της συνάρτησης) το χρησιμοποιούμε για να φτιάχνουμε URLs χωρίς να τα γράφουμε με το χέρι:

```python
url_for('index')          # → '/'
```

---

<!-- _class: small -->

## Request και response στο Flask

```python
from flask import Flask, request, make_response

app = Flask(__name__)

@app.route('/hello', methods=['GET', 'POST'])
def hello():
    request.method                     # 'GET' ή 'POST'
    request.args.get('page')           # query string: /hello?page=2
    request.form.get('name')           # πεδία φόρμας (το body ενός POST)
    request.get_json(silent=True)      # body σε JSON (None αν δεν είναι JSON)
    request.headers.get('User-Agent')  # headers
    request.cookies.get('theme')       # cookies

    resp = make_response('<h1>Γεια!</h1>', 200)
    resp.headers['Cache-Control'] = 'no-store'
    resp.set_cookie('theme', 'dark', httponly=True)
    return resp
```

Αντί για `make_response`, μια view μπορεί να επιστρέψει απλώς ένα string (`200`, `text/html`), ένα `dict` (JSON), ένα tuple όπως `return 'Δεν βρέθηκε', 404`, ή ένα `redirect(url_for('index'))` (`302` με `Location`).

---

## HTML templates

```python
from flask import Flask, render_template

app = Flask(__name__)


@app.route('/')
def index():
    return render_template('index.html', title='Αρχική', users=['Μαρία', 'Γιώργος'])
```

```html
<!-- templates/index.html -->
<h1>{{ title }}</h1>
<ul>
  {% for user in users %}
    <li>{{ user }}</li>
  {% endfor %}
</ul>
```

---

## Πώς δουλεύει ένα template

![center w:1050](images/web-flask/28-templates.svg)

- `{{ ... }}`: εμφάνιση μιας τιμής, με αυτόματο **escape** (προστασία από XSS).
- `{% ... %}`: εντολές (`for`, `if`, `extends`, `block`).

Παλιότερα παραδείγματα τρέχουν την εφαρμογή με `if __name__ == '__main__': app.run(debug=True)` και `python main.py`. Λειτουργεί, αλλά ο προτεινόμενος τρόπος είναι η εντολή `flask`.

---

## Σε Windows PowerShell

```powershell
# μία φορά, αν το PowerShell δεν αφήνει να τρέξουν scripts (με -Scope CurrentUser δεν θέλει admin)
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned

py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install flask

# δημιουργούμε το main.py και:
flask --app main run --debug
```

Σε παλιότερους οδηγούς θα δείτε `$env:FLASK_APP="main.py"`, `$env:FLASK_ENV="development"` και `flask run`. Το `FLASK_APP` δουλεύει ακόμα, αλλά το **`FLASK_ENV` έχει καταργηθεί** από το Flask 2.3: στη θέση του δίνουμε `--debug`.

---

## Ένα request από άκρη σε άκρη

![center h:560](images/web-flask/29-end-to-end.svg)

---

<!-- _class: smaller -->

## Links

**Web**

- [MDN: An overview of HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP/Overview) · [Status codes](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status) · [MIME types](https://developer.mozilla.org/en-US/docs/Web/HTTP/Basics_of_HTTP/MIME_types)
- [MDN: HTTP messages](https://developer.mozilla.org/en-US/docs/Web/HTTP/Messages) · [Cookies](https://developer.mozilla.org/en-US/docs/Web/HTTP/Cookies) · [Caching](https://developer.mozilla.org/en-US/docs/Web/HTTP/Caching) · [Content negotiation](https://developer.mozilla.org/en-US/docs/Web/HTTP/Content_negotiation)
- [Cloudflare: What is a computer port?](https://www.cloudflare.com/learning/network-layer/what-is-a-computer-port/)
- [How the internet works](https://www.informationisbeautifulawards.com/showcase/592-how-the-internet-works) · [What is ARP](https://www.networkacademy.io/ccna/ethernet/what-is-arp)
- [URI vs URL vs URN](https://danielmiessler.com/study/difference-between-uri-url/) · [HTTP request headers](https://flaviocopes.com/http-request-headers/)
- [What HTTP/2 is](https://gcore.com/materials/what-http-2-is-and-how-it-helps-speed-up-websites/) · [Proxying at different TCP/IP levels](https://miuv.blog/2022/09/15/network-proxy-proxying-at-different-tcp-ip-model-levels/)

**Python και Flask**

- [Flask documentation](https://flask.palletsprojects.com/en/stable/) · [The Flask Mega-Tutorial](https://blog.miguelgrinberg.com/post/the-flask-mega-tutorial-part-i-hello-world)
- [Python virtual environments: a primer](https://realpython.com/python-virtual-environments-a-primer/) · [What is pip](https://realpython.com/what-is-pip/)
- [What is WSGI](https://medium.com/analytics-vidhya/what-is-wsgi-web-server-gateway-interface-ed2d290449e) · [How WSGI works (video)](https://www.youtube.com/watch?v=UklcIDgHtwQ) · [Flask contexts](https://testdriven.io/blog/flask-contexts-advanced/)
