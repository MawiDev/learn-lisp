;; ============================================================
;;  MEDIO 3 - Strutture dati: struct, hash-table, array
;; ============================================================
;;
;;  Fino a ora abbiamo usato solo LISTE. Vanno bene per tante
;;  cose, ma:
;;     - accesso in posizione K e' O(K)  (lento per K grande)
;;     - sono scomode per "record" con campi nominati
;;
;;  Common Lisp offre:
;;     - DEFSTRUCT  -> record con campi nominati
;;     - HASH-TABLE -> dizionari chiave->valore
;;     - ARRAY      -> vettori/matrici ad accesso diretto
;; ============================================================


;; ------------------------------------------------------------
;;  1. DEFSTRUCT: record con campi nominati
;; ------------------------------------------------------------
;;     (defstruct NOME campo1 campo2 ...)
;;  Da questo Lisp genera automaticamente:
;;     - costruttore:  (make-NOME :campo1 v :campo2 w)
;;     - accessori:    (NOME-campo1 oggetto), (NOME-campo2 oggetto)
;;     - predicato:    (NOME-p oggetto)
;;     - copiatore:    (copy-NOME oggetto)
;; ------------------------------------------------------------
(defstruct persona
  nome
  cognome
  (eta 0))                ; valore di default

(defvar *p* (make-persona :nome "Ada" :cognome "Lovelace" :eta 36))

(format t "~a ~a, ~a anni~%"
        (persona-nome *p*)
        (persona-cognome *p*)
        (persona-eta *p*))

(format t "e' persona? ~a~%" (persona-p *p*))        ; T
(format t "e' persona '(a b)? ~a~%" (persona-p '(a b)))  ; NIL

;;  I campi sono modificabili con SETF:
(setf (persona-eta *p*) 37)
(format t "nuova eta = ~a~%" (persona-eta *p*))


;; ------------------------------------------------------------
;;  2. HASH-TABLE: dizionari
;; ------------------------------------------------------------
;;     (make-hash-table :test #'equal)
;;
;;     :test indica come confrontare le chiavi.
;;        eql    default (numeri e simboli)
;;        equal  per stringhe e liste
;;        equalp case-insensitive, ecc.
;; ------------------------------------------------------------
(defvar *capitali* (make-hash-table :test #'equal))

(setf (gethash "Italia"  *capitali*) "Roma")
(setf (gethash "Francia" *capitali*) "Parigi")
(setf (gethash "Spagna"  *capitali*) "Madrid")

(format t "capitale Italia = ~a~%" (gethash "Italia" *capitali*))

;;  GETHASH ritorna due valori: (valore, presente?)
(multiple-value-bind (v presente) (gethash "Germania" *capitali*)
  (format t "Germania: ~a / presente? ~a~%" v presente))  ; NIL / NIL

;;  Rimuovere:
(remhash "Spagna" *capitali*)

;;  Iterare:
(maphash (lambda (k v) (format t "  ~a -> ~a~%" k v))
         *capitali*)


;; ------------------------------------------------------------
;;  3. ARRAY: vettori a indice
;; ------------------------------------------------------------
;;     (make-array 5)             vettore di 5 elementi (default NIL)
;;     (make-array '(3 4))        matrice 3x4
;;     (make-array 5 :initial-element 0)
;;
;;  Si accede con AREF.  Si modifica con (setf (aref ...) val).
;; ------------------------------------------------------------
(defvar *v* (make-array 5 :initial-element 0))

(dotimes (i 5)
  (setf (aref *v* i) (* i i)))

(format t "vettore: ~a~%" *v*)          ; #(0 1 4 9 16)
(format t "v[3] = ~a~%" (aref *v* 3))   ; 9

;;  Matrice:
(defvar *m* (make-array '(2 3) :initial-element 0))
(setf (aref *m* 0 1) 99)
(format t "m[0,1] = ~a~%" (aref *m* 0 1))

;;  Array "estendibile" (tipo std::vector):
(defvar *dyn* (make-array 0 :adjustable t :fill-pointer 0))
(vector-push-extend 'a *dyn*)
(vector-push-extend 'b *dyn*)
(vector-push-extend 'c *dyn*)
(format t "dyn = ~a (lun ~a)~%" *dyn* (length *dyn*))


;; ------------------------------------------------------------
;;  4. Stringhe sono vettori di caratteri
;; ------------------------------------------------------------
(format t "~a~%" (aref "ciao" 1))    ; #\i
(format t "~a~%" (length "ciao"))    ; 4


;; ------------------------------------------------------------
;;  5. Quale scegliere?
;; ------------------------------------------------------------
;;     dati omogenei e sequenziali, pochi            -> LISTA
;;     record con campi nominati                     -> DEFSTRUCT
;;     mappe chiave->valore, lookup frequenti        -> HASH-TABLE
;;     sequenze con indice, performance              -> ARRAY
;;     dati complessi con ereditarieta'              -> CLOS (lezione 5)
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  6. Esercizi
;; ------------------------------------------------------------

;; --- Es. 3.1: rubrica ----------------------------------------
(defstruct contatto nome telefono email)

(defvar *rubrica* (make-hash-table :test #'equal))

(defun aggiungi-contatto (c)
  (setf (gethash (contatto-nome c) *rubrica*) c))

(defun cerca (nome)
  (gethash nome *rubrica*))

(aggiungi-contatto (make-contatto :nome "Ada" :telefono "123" :email "a@b"))
(aggiungi-contatto (make-contatto :nome "Guy" :telefono "456" :email "g@h"))

(let ((c (cerca "Ada")))
  (when c
    (format t "trovato: ~a / ~a~%"
            (contatto-telefono c)
            (contatto-email c))))


;; --- Es. 3.2: istogramma -------------------------------------
;;  Conta le occorrenze di ciascun elemento.
(defun istogramma (lst)
  (let ((h (make-hash-table :test #'equal)))
    (dolist (x lst h)
      (incf (gethash x h 0)))))       ; 0 = default se assente

(let ((h (istogramma '(a b a c a b d))))
  (maphash (lambda (k v) (format t "  ~a: ~a~%" k v)) h))
