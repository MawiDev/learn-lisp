;; ============================================================
;;  LEZIONE 0 - La filosofia di Lisp
;; ============================================================
;;
;;  Prima di scrivere codice, capiamo PERCHE' Lisp e' fatto
;;  cosi' strano. Non sono scelte arbitrarie: ognuna risolve
;;  un problema concettuale preciso. Quando lo avrai capito,
;;  le parentesi smetteranno di sembrare fastidiose e
;;  inizieranno a sembrare ovvie.
;;
;;  Fonti principali citate in questa lezione:
;;    - Paul Graham, "What Made Lisp Different"
;;      https://paulgraham.com/diff.html
;;    - Paul Graham, "Beating the Averages"
;;      https://paulgraham.com/avg.html
;;    - "How Lisp Became God's Own Programming Language"
;;      https://twobithistory.org/2018/10/14/lisp.html
;;    - John McCarthy, "History of Lisp" (1979)
;;      http://jmc.stanford.edu/articles/lisp/lisp.pdf
;; ============================================================


;; ------------------------------------------------------------
;;  1. Da dove viene Lisp
;; ------------------------------------------------------------
;;  1958. MIT. John McCarthy sta cercando un linguaggio per
;;  fare "intelligenza artificiale" sull'IBM 704. Vuole due cose:
;;
;;    a) la potenza matematica di Fortran (espressioni algebriche);
;;    b) la capacita' di IPL di manipolare LISTE di simboli.
;;
;;  McCarthy parte da un'idea radicale: invece di progettare
;;  la sintassi e poi il compilatore, parte dalla MATEMATICA.
;;  Prende il lambda-calcolo di Alonzo Church (1936) e cerca
;;  di "assiomatizzare il calcolo" con 7 primitive elementari.
;;
;;  Il risultato era pensato come un oggetto teorico. Poi lo
;;  studente Steve Russell disse "ehi, posso IMPLEMENTARLO" e
;;  scrisse EVAL in codice macchina. Da teoria era diventato
;;  un linguaggio vero.
;;
;;  McCarthy scrivera' poi che Lisp occupa "some kind of
;;  approximate local optimum in the space of programming
;;  languages" -- cioe': non e' perfetto, ma siamo vicini a
;;  un minimo locale. E' un giudizio dell'inventore stesso.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  2. L'idea centrale: CODE IS DATA  (omoiconicita')
;; ------------------------------------------------------------
;;  Nei linguaggi tradizionali il codice e' TESTO che il
;;  compilatore parsa producendo un "albero sintattico" (AST)
;;  interno, nascosto al programmatore.
;;
;;  In Lisp quell'AST NON e' nascosto: TU lo scrivi direttamente.
;;  Una parentesi aperta e' un nodo, gli argomenti sono i figli.
;;
;;     (+ 1 (* 2 3))   <-- questo E' l'albero:
;;
;;            +
;;           / \
;;          1   *
;;             / \
;;            2   3
;;
;;  Le parentesi non sono "rumore", sono la STRUTTURA.
;;  Questa proprieta' si chiama OMOICONICITA': "stessa icona",
;;  cioe' il codice e i dati hanno la STESSA rappresentazione.
;;
;;  Conseguenza sconvolgente: un programma Lisp puo' leggere,
;;  manipolare e GENERARE altro codice Lisp come se fosse una
;;  lista qualunque. Non ti serve un parser: ce l'hai gratis.
;;  Questo e' il fondamento delle MACRO (le vedrai ai concetti
;;  medi) ed e' la cosa che nessun altro linguaggio mainstream
;;  ha davvero.
;; ------------------------------------------------------------

;;  Piccola dimostrazione: lo stesso dato puo' essere "dati" o
;;  "codice" a seconda di come lo trattiamo.
(defvar *espr* '(+ 1 2))       ; lo tratto come LISTA di 3 elementi

(format t "come dato, lunghezza = ~a~%"  (length *espr*))   ; 3
(format t "come dato, primo    = ~a~%"  (first  *espr*))   ; +
(format t "come codice, vale   = ~a~%"  (eval   *espr*))   ; 3

;;  Fermati un secondo. Quello che hai appena fatto e'
;;  impensabile in Java, C, Python, Go, Rust. In Lisp e' la
;;  normalita' del lunedi' mattina.


;; ------------------------------------------------------------
;;  3. Le nove idee di McCarthy (Paul Graham)
;; ------------------------------------------------------------
;;  Paul Graham in "What Made Lisp Different" elenca le 9 idee
;;  che Lisp aveva nel 1958 e che il resto del mondo ha copiato
;;  (o deve ancora copiare). Te le riassumo perche' quando usi
;;  un linguaggio moderno stai usando Lisp del 1958 senza saperlo.
;;
;;    1. IF-THEN-ELSE come COSTRUTTO.
;;       Prima di Lisp c'erano solo salti condizionati (goto).
;;       L'if e' un'invenzione di McCarthy.
;;
;;    2. FUNZIONI DI PRIMA CLASSE.
;;       Puoi passare una funzione come argomento e ritornarla
;;       come valore. Cosa ovvia oggi; nel '58 era eresia.
;;
;;    3. RICORSIONE supportata nativamente.
;;       Fortran non ce l'aveva.
;;
;;    4. DYNAMIC TYPING: le variabili sono puntatori, i TIPI
;;       stanno sui valori, non sulle variabili.
;;
;;    5. GARBAGE COLLECTION automatica.
;;       Non devi liberare memoria: ci pensa il linguaggio.
;;
;;    6. PROGRAMMI = ESPRESSIONI, non sequenze di statement.
;;       Ogni costrutto RITORNA un valore. Niente "statement"
;;       speciali (come 'return' o ';' separatore).
;;
;;    7. Tipo SIMBOLO.
;;       Nomi interni al linguaggio, confrontabili per
;;       puntatore in O(1). Ne parliamo nella lezione 04.
;;
;;    8. NOTAZIONE PER IL CODICE come ALBERO DI SIMBOLI.
;;       Le famose parentesi. Abilita l'omoiconicita' e le macro.
;;
;;    9. NIENTE DISTINZIONE tra read-time, compile-time e runtime.
;;       Significa che a compilazione puoi girare codice arbitrario,
;;       e quel codice puo' costruire altro codice. Il motore a
;;       razzo delle macro.
;;
;;  Graham osserva: "the default language has gradually evolved
;;  toward Lisp." Le idee 1-5 sono ormai ovunque; la 6 sta
;;  arrivando (Rust, Kotlin, Scala); la 8 e la 9 restano quasi
;;  esclusive della famiglia Lisp.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  4. Programmare per espressioni, non per comandi
;; ------------------------------------------------------------
;;  In C/Java:
;;     int x;
;;     if (cond) { x = 10; } else { x = 20; }
;;
;;  In Lisp:
;;     (let ((x (if cond 10 20))) ...)
;;
;;  L'if NON "fa" qualcosa: RITORNA un valore. Ogni forma e'
;;  un'espressione. Non c'e' differenza tra "qualcosa che si
;;  valuta" e "qualcosa che si esegue". Questo rende il codice
;;  componibile come algebra: puoi mettere una (sub-)espressione
;;  ovunque ce ne sia un'altra dello stesso tipo.
;;
;;  E' la stessa idea che oggi trovi nei "linguaggi funzionali"
;;  moderni. Lisp l'aveva 50 anni prima.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  5. Il REPL: pensare nel dialogo
;; ------------------------------------------------------------
;;  REPL = Read - Eval - Print - Loop.
;;  Il REPL NON e' un gadget del debugger. E' il modo in cui
;;  si pensa in Lisp.
;;
;;  Flusso di lavoro tipico:
;;     1. scrivi una piccola funzione nel file .lisp
;;     2. la carichi nel REPL (C-x C-e in Emacs+SLIME)
;;     3. la provi con vari input
;;     4. la riscrivi, la ricarichi -- l'applicazione NON si
;;        ferma, la funzione si sostituisce A CALDO
;;     5. ripeti finche' la funzione fa cio' che vuoi
;;
;;  Nei linguaggi "compila-esegui" (C, Java, Rust) ogni giro
;;  richiede di rifare il build completo. In Lisp il giro e'
;;  istantaneo e SULL'APPLICAZIONE VIVA. Alcuni sistemi Lisp
;;  sono rimasti in esecuzione per anni, con il codice che
;;  cambiava senza mai spegnerli.
;;
;;  Questo e' il motivo per cui i vecchi lispisti sostengono
;;  di "non volere piu' tornare indietro". Non e' la sintassi:
;;  e' il ciclo di feedback.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  6. Bottom-up: il programma sale incontro al problema
;; ------------------------------------------------------------
;;  Graham, in "Beating the Averages", dice che in Lisp non
;;  scrivi un'applicazione sopra un linguaggio. Fai DUE cose
;;  insieme:
;;
;;     a) scrivi un LINGUAGGIO SU MISURA per il tuo problema
;;        (usando funzioni e macro);
;;     b) scrivi l'applicazione in quel linguaggio.
;;
;;  Il risultato e' che il codice di dominio tende a "leggersi
;;  come una descrizione del problema", e le tue funzioni
;;  ausiliarie formano un DSL (Domain Specific Language) per
;;  quel problema.
;;
;;  Questo e' il senso della famosa battuta:
;;     "Lisp isn't a language, it's a building material."
;;                                             -- Alan Kay
;;
;;  E di quest'altra:
;;     "Lisp is a programmable programming language."
;;                                    -- John Foderaro (1991)
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  7. Minimalismo: il linguaggio e' quasi tutto se stesso
;; ------------------------------------------------------------
;;  Lisp puo' essere definito con 7 primitive:
;;     quote, atom, eq, car, cdr, cons, cond
;;  piu' il lambda. Tutto il resto (defun, if, let, loop,
;;  perfino defmacro) puo' essere COSTRUITO in cima a queste.
;;
;;  McCarthy presento' EVAL -- l'interprete di Lisp scritto in
;;  Lisp -- in MEZZA pagina. Alan Kay lo definiva "the Maxwell's
;;  equations of software": una formula cosi' compatta e
;;  potente da spiegare come funziona OGNI interprete.
;;
;;  Questa proprieta' -- il linguaggio e' trasparente a se
;;  stesso -- e' cio' che rende possibile l'estensione tramite
;;  macro. In Python tu NON puoi aggiungere una nuova keyword
;;  alla sintassi. In Lisp la aggiungi in 5 righe.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  8. Perche' le PARENTESI?
;; ------------------------------------------------------------
;;  A questo punto dovrebbe essere chiaro:
;;     - la parentesi NON e' un delimitatore come le graffe in C.
;;     - la parentesi e' una COPPIA DI CONS. Costruisce il nodo
;;       dell'albero di sintassi.
;;     - rappresenta ESATTAMENTE una chiamata/lista, senza
;;       regole speciali di precedenza.
;;     - senza di esse, non avresti omoiconicita'. E senza
;;       omoiconicita', Lisp non sarebbe Lisp.
;;
;;  La "regolarita' ossessiva" della sintassi e' una FEATURE:
;;  zero ambiguita', zero sorprese, il parser lo scrivi in
;;  dieci righe, le macro sono possibili.
;;
;;  Se ti sembra che siano troppe, e' solo perche' sei abituato
;;  a linguaggi che NASCONDONO l'AST. Dopo un po' ti accorgerai
;;  che sono sempre LA GIUSTA quantita'.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  9. Perche' studiarlo oggi (anche se lavori in altri linguaggi)
;; ------------------------------------------------------------
;;  Eric Raymond, "How to Become a Hacker":
;;
;;     "Lisp is worth learning for a different reason -- the
;;      profound enlightenment experience you will have when you
;;      finally get it. That experience will make you a better
;;      programmer for the rest of your days, even if you never
;;      actually use Lisp itself a lot."
;;
;;  Cose che ti porterai con te anche se poi torni a Python:
;;    - pensare per espressioni invece che per statement;
;;    - riconoscere quando un problema vuole un DSL;
;;    - intuire la differenza tra sintassi e semantica;
;;    - capire cosa fa davvero un macro (anche in Rust/Scala);
;;    - scrivere codice piu' componibile.
;;
;;  Quasi ogni grande idea degli ultimi 30 anni nei linguaggi
;;  mainstream era gia' dentro Lisp. Imparare Lisp e' il modo
;;  piu' veloce per vedere quelle idee nella loro forma pura.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  10. Come e' organizzato il corso
;; ------------------------------------------------------------
;;  Partiamo dalla sintassi (lezione 01) e saliamo: condizionali,
;;  let, liste, iterazione, ricorsione, I/O. Poi concetti medi:
;;  higher-order, closure, strutture dati, MACRO, CLOS,
;;  condizioni, package.
;;
;;  La macro e' il momento in cui "scatta" il meccanismo: fino
;;  ad allora Lisp sembra "un linguaggio funzionale con parentesi".
;;  Dalla lezione sulle macro in poi capirai perche' e' un'altra
;;  cosa. Tieni duro fino a li'.
;;
;;  Regola pratica: NON leggere il corso come un libro. Carica
;;  ogni file nel REPL, rompi gli esempi, modifica i parametri,
;;  invertili. La conoscenza entra dalle dita.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  Citazioni da ricordare
;; ------------------------------------------------------------
;;    "Lisp is the greatest single programming language ever
;;     designed."                                  -- Alan Kay
;;
;;    "Lisp has jokingly been called 'the most intelligent way
;;     to misuse a computer'."                 -- Edsger Dijkstra
;;
;;    "Lisp isn't a language, it's a building material."
;;                                                -- Alan Kay
;;
;;    "Any sufficiently complicated C or Fortran program
;;     contains an ad hoc, informally-specified, bug-ridden,
;;     slow implementation of half of Common Lisp."
;;                                   -- Philip Greenspun (1993)
;;
;;  Ora puoi aprire  01-fondamenta.lisp  con altri occhi.
;; ------------------------------------------------------------
