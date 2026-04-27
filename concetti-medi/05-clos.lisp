;; ============================================================
;;  MEDIO 5 - CLOS: Common Lisp Object System
;; ============================================================
;;
;;  CLOS e' il sistema a oggetti di Common Lisp.
;;  E' MOLTO diverso da Java/Python:
;;     - i METODI non "appartengono" a una classe, vivono da soli
;;       e si specializzano sulle classi dei loro argomenti;
;;     - puoi specializzare su PIU' argomenti (multi-methods);
;;     - ereditarieta' multipla;
;;     - i metodi si combinano (:before, :after, :around).
;;
;;  Oggi vediamo le basi: defclass, make-instance, defgeneric,
;;  defmethod, ereditarieta'.
;; ============================================================


;; ------------------------------------------------------------
;;  1. DEFCLASS: definire una classe
;; ------------------------------------------------------------
;;     (defclass NOME (SUPERCLASSI)
;;        ((slot1 :initarg :slot1 :accessor slot1 :initform valore)
;;         (slot2 ...))
;;        OPZIONI-CLASSE)
;;
;;  :initarg   nome della chiave usata in make-instance
;;  :accessor  crea un "getter" (che e' anche un SETF place -> setter)
;;  :initform  valore iniziale di default
;; ------------------------------------------------------------
(defclass animale ()
  ((nome :initarg :nome :accessor nome)
   (zampe :initarg :zampe :accessor zampe :initform 4)))

(defvar *rex* (make-instance 'animale :nome "Rex" :zampe 4))

(format t "~a ha ~a zampe~%" (nome *rex*) (zampe *rex*))


;; ------------------------------------------------------------
;;  2. DEFGENERIC + DEFMETHOD: metodi generici
;; ------------------------------------------------------------
;;  In CLOS un "metodo" NON sta dentro la classe. Definisci
;;  prima una FUNZIONE GENERICA (defgeneric) che descrive la
;;  "forma" del metodo, poi uno o piu' DEFMETHOD che la
;;  implementano per specifiche classi.
;; ------------------------------------------------------------
(defgeneric suono (animale)
  (:documentation "Il verso tipico dell'animale."))

(defmethod suono ((a animale))
  (format nil "(un animale generico)"))

;;  Sottoclasse:
(defclass cane (animale) ())     ; nessun nuovo slot
(defclass gatto (animale) ())

(defmethod suono ((c cane))  "Bau!")
(defmethod suono ((g gatto)) "Miao!")

(format t "~a dice: ~a~%" (nome *rex*) (suono *rex*))     ; animale generico
(let ((fido (make-instance 'cane  :nome "Fido"))
      (mici (make-instance 'gatto :nome "Micia")))
  (format t "~a dice: ~a~%" (nome fido) (suono fido))     ; Bau!
  (format t "~a dice: ~a~%" (nome mici) (suono mici)))    ; Miao!


;; ------------------------------------------------------------
;;  3. Metodi "multi-argomento" (multi-methods)
;; ------------------------------------------------------------
;;  Puoi specializzare piu' di un argomento. E' una cosa che
;;  Java e Python NON hanno senza trucchi.
;; ------------------------------------------------------------
(defgeneric incontra (a b))

(defmethod incontra ((a cane)  (b gatto)) "il cane abbaia al gatto")
(defmethod incontra ((a gatto) (b cane))  "il gatto soffia al cane")
(defmethod incontra ((a animale) (b animale)) "due animali si annusano")

(let ((c (make-instance 'cane  :nome "Rex"))
      (g (make-instance 'gatto :nome "Micia")))
  (format t "~a~%" (incontra c g))
  (format t "~a~%" (incontra g c))
  (format t "~a~%" (incontra c c)))


;; ------------------------------------------------------------
;;  4. Combinazione: :before, :after, :around
;; ------------------------------------------------------------
;;  Un metodo primario e' il "vero" metodo.
;;  :before viene eseguito prima, :after dopo.
;;  Utili per logging, validazione, side-effect.
;; ------------------------------------------------------------
(defmethod suono :before ((a animale))
  (format t "[sto per far parlare ~a]~%" (nome a)))

(defmethod suono :after ((a animale))
  (format t "[ha parlato]~%"))

(let ((f (make-instance 'cane :nome "Fido")))
  (format t "verso: ~a~%" (suono f)))


;; ------------------------------------------------------------
;;  5. Ereditarieta' e WITH-SLOTS
;; ------------------------------------------------------------
(defclass persona ()
  ((nome    :initarg :nome    :accessor nome)
   (eta     :initarg :eta     :accessor eta)))

(defclass studente (persona)
  ((matricola :initarg :matricola :accessor matricola)))

(defmethod presentati ((s studente))
  ;;  WITH-SLOTS: dentro il body uso i nomi degli slot come
  ;;  se fossero variabili locali (senza chiamare l'accessore).
  (with-slots (nome eta matricola) s
    (format t "Sono ~a, ~a anni, matricola ~a~%" nome eta matricola)))

(defgeneric presentati (x))      ; dichiaro che esiste
(defmethod presentati ((p persona))
  (format t "Sono ~a, ~a anni~%" (nome p) (eta p)))

(presentati (make-instance 'persona :nome "Guido" :eta 40))
(presentati (make-instance 'studente :nome "Ada" :eta 20 :matricola "A123"))


;; ------------------------------------------------------------
;;  6. Confronto con altri OOP
;; ------------------------------------------------------------
;;     Java:         metodi = funzioni dentro la classe.
;;     Python:       metodi = funzioni dentro la classe (dispatch su self).
;;     CLOS:         metodi = definizioni indipendenti che si scelgono
;;                   guardando i tipi di TUTTI gli argomenti specializzati.
;;
;;  Vantaggi CLOS:
;;     - aggiungi metodi a classi ESISTENTI senza modificarle;
;;     - dispatch su piu' argomenti risolve naturalmente
;;       il "double dispatch problem";
;;     - combinazioni :before/:after sostituiscono molti pattern
;;       (template method, observer parziale, decoratori).
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  7. Esercizi
;; ------------------------------------------------------------

;; --- Es. 5.1: figura geometrica ------------------------------
(defclass figura () ())
(defclass cerchio (figura)
  ((raggio :initarg :raggio :accessor raggio)))
(defclass rettangolo (figura)
  ((base    :initarg :base    :accessor base)
   (altezza :initarg :altezza :accessor altezza)))

(defgeneric area (f))
(defmethod area ((c cerchio))
  (* pi (raggio c) (raggio c)))
(defmethod area ((r rettangolo))
  (* (base r) (altezza r)))

(format t "area cerchio r=3     = ~a~%" (area (make-instance 'cerchio :raggio 3)))
(format t "area rett 4x5        = ~a~%" (area (make-instance 'rettangolo :base 4 :altezza 5)))


;; --- Es. 5.2: logger con :around -----------------------------
;;  :around avvolge TUTTI i metodi primari / before / after.
;;  Deve chiamare (call-next-method) per eseguire il resto.
(defmethod area :around ((f figura))
  (format t "[calcolo area di ~a]~%" (type-of f))
  (let ((a (call-next-method)))
    (format t "[area = ~a]~%" a)
    a))

(area (make-instance 'cerchio :raggio 2))
