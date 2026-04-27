;; ============================================================
;;  LEZIONE 6 - Ricorsione: il modo "lispiano" di ragionare
;; ============================================================
;;
;;  Una funzione e' RICORSIVA se chiama se stessa.
;;  In Lisp e' lo stile PIU' NATURALE per lavorare con le liste,
;;  perche' una lista e' ricorsiva per costruzione:
;;
;;       lista = (PRIMO . RESTO-DELLA-LISTA)
;;
;;  Ogni funzione ricorsiva ha DUE parti:
;;     1. CASO BASE   -> quando fermarsi  (niente chiamata ricorsiva)
;;     2. CASO INDUTTIVO -> "come si riduce al problema piu' piccolo"
;;
;;  REGOLA D'ORO: scrivi SEMPRE prima il caso base.
;;  Se lo dimentichi, ottieni ricorsione infinita -> stack overflow.
;; ============================================================


;; ------------------------------------------------------------
;;  1. Fattoriale ricorsivo
;; ------------------------------------------------------------
;;     0! = 1                          <- caso base
;;     n! = n * (n-1)!                 <- caso induttivo
;; ------------------------------------------------------------
(defun fatt (n)
  (if (zerop n)            ; zerop = "e' zero?"
      1                    ; caso base
      (* n (fatt (1- n))))) ; caso induttivo  (1- n = n-1)

(format t "5! = ~a~%" (fatt 5))    ; 120


;; ------------------------------------------------------------
;;  2. Lunghezza di una lista (implementata a mano)
;; ------------------------------------------------------------
;;     lunghezza di ()       = 0
;;     lunghezza di (x . R)  = 1 + lunghezza di R
;; ------------------------------------------------------------
(defun mia-length (lst)
  (if (null lst)
      0
      (1+ (mia-length (rest lst)))))

(format t "len (a b c d) = ~a~%" (mia-length '(a b c d)))


;; ------------------------------------------------------------
;;  3. Somma degli elementi di una lista
;; ------------------------------------------------------------
(defun somma (lst)
  (if (null lst)
      0
      (+ (first lst) (somma (rest lst)))))

(format t "somma (1 2 3 4 5) = ~a~%" (somma '(1 2 3 4 5)))


;; ------------------------------------------------------------
;;  4. Membership: x appartiene alla lista?
;; ------------------------------------------------------------
(defun mia-member (x lst)
  (cond ((null lst)            nil)             ; base: lista vuota -> no
        ((equal x (first lst)) t)               ; trovato!
        (t (mia-member x (rest lst)))))         ; cerca nel resto

(format t "3 in (1 2 3 4)? ~a~%" (mia-member 3 '(1 2 3 4)))  ; T
(format t "9 in (1 2 3 4)? ~a~%" (mia-member 9 '(1 2 3 4)))  ; NIL


;; ------------------------------------------------------------
;;  5. Costruire una nuova lista in modo ricorsivo
;; ------------------------------------------------------------
;;  Duplica ogni elemento:  (1 2 3) -> (1 1 2 2 3 3)
;;  Schema: CONS dell'elemento sul risultato della chiamata ricorsiva.
;; ------------------------------------------------------------
(defun duplica (lst)
  (if (null lst)
      nil
      (cons (first lst)
            (cons (first lst)
                  (duplica (rest lst))))))

(format t "duplica = ~a~%" (duplica '(1 2 3)))   ; (1 1 2 2 3 3)


;; ------------------------------------------------------------
;;  6. Occhio allo STACK
;; ------------------------------------------------------------
;;  Ogni chiamata ricorsiva occupa un po' di stack.
;;  Per liste di milioni di elementi puoi superare il limite.
;;  Soluzioni:
;;     - ricorsione IN CODA (tail recursion)  [implementazione-dipendente]
;;     - usare LOOP/DOLIST
;;     - usare mapcar/reduce (vedremo nei concetti medi)
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  7. Esercizi
;; ------------------------------------------------------------

;; --- Esercizio 6.1: potenza ricorsiva ------------------------
;;     base^0       = 1
;;     base^n       = base * base^(n-1)
(defun potenza (base esp)
  (if (zerop esp)
      1
      (* base (potenza base (1- esp)))))

(format t "2^10 = ~a~%" (potenza 2 10))   ; 1024


;; --- Esercizio 6.2: conta occorrenze -------------------------
(defun conta (x lst)
  (cond ((null lst) 0)
        ((equal x (first lst)) (1+ (conta x (rest lst))))
        (t (conta x (rest lst)))))

(format t "~a~%" (conta 'a '(a b a c a d)))   ; 3


;; --- Esercizio 6.3: inverti una lista ------------------------
;;  Suggerimento: usa APPEND con una lista di un solo elemento.
(defun mia-reverse (lst)
  (if (null lst)
      nil
      (append (mia-reverse (rest lst))
              (list (first lst)))))

(format t "reverse = ~a~%" (mia-reverse '(1 2 3 4)))


;; ------------------------------------------------------------
;;  8. Metodo di lavoro (consigliato)
;; ------------------------------------------------------------
;;  Quando scrivi una funzione ricorsiva, fai SEMPRE cosi':
;;    1. Qual e' il caso piu' piccolo possibile? (lista vuota? 0?)
;;       -> e' il CASO BASE.
;;    2. Se avessi GIA' la risposta per il problema piu' piccolo,
;;       come otterrei la risposta per il problema intero?
;;       -> e' il CASO INDUTTIVO.
;;    3. Scrivi prima il caso base, poi il caso induttivo.
;;
;;  Questo stile di ragionamento si chiama "wishful thinking":
;;  fai FINTA che la chiamata ricorsiva "funzioni gia'".
;; ------------------------------------------------------------
