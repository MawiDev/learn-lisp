;; ============================================================
;;  MEDIO 7 - Pacchetti (packages)
;; ============================================================
;;
;;  Un PACKAGE in Common Lisp e' un NAMESPACE per i SIMBOLI.
;;  Serve a:
;;     - evitare collisioni di nomi tra librerie diverse;
;;     - distinguere le API pubbliche dai dettagli interni.
;;
;;  Differenza chiave con Python/Java:
;;     il package NON e' un file, NON e' un modulo fisico.
;;     E' semplicemente una tabella "nome -> simbolo".
;;     Piu' file possono vivere dentro lo stesso package,
;;     e un file puo' saltare tra piu' package.
;; ============================================================


;; ------------------------------------------------------------
;;  1. Simboli e package: notazione
;; ------------------------------------------------------------
;;     simbolo           -> cercato nel package corrente
;;     pkg:simbolo       -> simbolo ESTERNO (esportato) di pkg
;;     pkg::simbolo      -> simbolo INTERNO di pkg (usare con cautela)
;;
;;  Il package corrente si legge in  *package*.
;;  Il package di default e'  COMMON-LISP-USER  (alias CL-USER).
;; ------------------------------------------------------------
(format t "package attuale = ~a~%" (package-name *package*))


;; ------------------------------------------------------------
;;  2. Definire un package: DEFPACKAGE
;; ------------------------------------------------------------
;;     (defpackage :nome
;;        (:use :cl ...)        ereditano simboli da questi
;;        (:export :sym1 ...)   API pubblica
;;        (:nicknames :alias))
;;
;;  Convenzione: usa i keyword (:foo) nel defpackage; poi per
;;  entrare nel package usi IN-PACKAGE.
;; ------------------------------------------------------------
(defpackage :calc
  (:use :cl)                              ; vedo +,-,*,/,defun,ecc.
  (:export :somma :differenza :moltiplica))

(in-package :calc)

(defun somma (a b) (+ a b))
(defun differenza (a b) (- a b))
(defun moltiplica (a b) (* a b))
(defun privata-util (x) (1+ x))           ; NON esportata

;;  Torno a CL-USER per fare da "cliente" della libreria.
(in-package :cl-user)


;; ------------------------------------------------------------
;;  3. Usare il package dall'esterno
;; ------------------------------------------------------------
;;  I due "due punti" :: funzionano anche per i simboli privati,
;;  ma per convenzione NON li usi: rispetti l'API esportata.
;; ------------------------------------------------------------
(format t "somma calc     = ~a~%" (calc:somma 3 4))
(format t "moltiplica     = ~a~%" (calc:moltiplica 6 7))
;;  Qui sotto funziona ma e' "sbucciare" il package:
(format t "privata (hack) = ~a~%" (calc::privata-util 5))


;; ------------------------------------------------------------
;;  4. Nickname e :use
;; ------------------------------------------------------------
;;     :nicknames   dai nomi corti al tuo pacchetto.
;;     :use         importa (senza prefisso) tutti gli external di un pkg.
;; ------------------------------------------------------------
(defpackage :my-app
  (:use :cl :calc)              ; ora vedo somma/differenza senza prefisso
  (:nicknames :app))

(in-package :my-app)

(format t "in my-app: ~a~%" (somma 100 200))   ; 300  (da :calc)

(in-package :cl-user)

(format t "dal nickname: ~a~%" (app::somma 1 1))


;; ------------------------------------------------------------
;;  5. Errori comuni con i package
;; ------------------------------------------------------------
;;   a) "Symbol FOO not external in package BAR."
;;      -> hai scritto bar:foo  ma foo non e' nella :export.
;;   b) Nome letto in un package, definito in un altro:
;;      se scrivi  (in-package :calc)  e poi digiti  SOMMA,
;;      Lisp CREA un nuovo simbolo  calc::somma  diverso da
;;      quello definito prima. E' la fonte n.1 di "funziona
;;      in CL-USER e non altrove".
;;   c) Ordine di caricamento: il defpackage deve precedere
;;      gli in-package e le defun, altrimenti i simboli
;;      finiscono nel package sbagliato.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  6. In pratica: come si organizza un progetto
;; ------------------------------------------------------------
;;  Una struttura tipica in un progetto reale:
;;
;;     mio-progetto.asd                     <- ASDF system
;;     src/
;;        package.lisp                      <- tutti i defpackage
;;        util.lisp                         <- (in-package :mio.util)
;;        core.lisp                         <- (in-package :mio.core)
;;
;;  ASDF (Another System Definition Facility) e' il "Make" di
;;  Common Lisp: dichiari i file, le dipendenze, carichi tutto
;;  con  (asdf:load-system :mio-progetto).
;;
;;  Quickproject di Zach Beane genera uno scheletro pronto:
;;     (ql:quickload :quickproject)
;;     (quickproject:make-project "~/src/mia-lib/" :depends-on '(:alexandria))
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  7. Esercizi
;; ------------------------------------------------------------

;; --- Es. 7.1: libreria 'strings' -----------------------------
(defpackage :stringhe
  (:use :cl)
  (:export :rovescia :maiuscolo :conta-vocali))

(in-package :stringhe)

(defun rovescia (s) (reverse s))
(defun maiuscolo (s) (string-upcase s))
(defun conta-vocali (s)
  (count-if (lambda (c) (find c "aeiouAEIOU")) s))

(in-package :cl-user)

(format t "rovescia    = ~a~%" (stringhe:rovescia "Lisp"))
(format t "maiuscolo   = ~a~%" (stringhe:maiuscolo "ciao"))
(format t "vocali      = ~a~%" (stringhe:conta-vocali "Common Lisp"))


;; --- Es. 7.2: estendere un package ---------------------------
;;  Aggiungi un nuovo simbolo al package stringhe esportandolo.
(in-package :stringhe)
(export 'palindroma)                       ; rendi esportabile
(defun palindroma (s)
  (equal s (reverse s)))
(in-package :cl-user)

(format t "palindroma 'anna'? ~a~%" (stringhe:palindroma "anna"))
(format t "palindroma 'lisp'? ~a~%" (stringhe:palindroma "lisp"))


;; ------------------------------------------------------------
;;  FINE del corso "concetti medi".
;;  Prossimi passi che ti consiglierei (livello avanzato):
;;     - Quicklisp e SBCL/SLIME+Emacs o Sly
;;     - tail calls, strutture persistenti (cl-containers, FSet)
;;     - concorrenza (bordeaux-threads, lparallel)
;;     - CFFI per chiamare C
;;     - Macro avanzate: code-walkers, hygienic patterns
;;     - CLOS avanzato: MOP (Meta-Object Protocol)
;;
;;  Ma prima: MACINA questi 14 file. Modificali, rompili,
;;  aggiungi tuoi esercizi. Solo cosi' Lisp entra nelle dita.
;; ------------------------------------------------------------
