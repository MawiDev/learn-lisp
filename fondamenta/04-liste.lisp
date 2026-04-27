;; ============================================================
;;  LEZIONE 4 - Le liste: l'anima di Lisp
;; ============================================================
;;
;;  LISP = "LISt Processing". Il codice STESSO e' una lista!
;;  (defun f (x) (* x x))  <-- questa e' una lista di 4 elementi.
;;
;;  Una lista e' una sequenza di elementi tra parentesi:
;;     (1 2 3)        lista di 3 numeri
;;     ("a" "b")      lista di 2 stringhe
;;     (1 "a" foo)    lista eterogenea
;;     ()             lista vuota == NIL
;; ============================================================


;; ------------------------------------------------------------
;;  1. CREARE una lista: QUOTE  vs  LIST
;; ------------------------------------------------------------
;;  Se scrivi  (1 2 3)  Lisp prova a CHIAMARE la funzione "1"
;;  con argomenti 2 e 3 -> errore.
;;
;;  Due modi per creare una lista letterale:
;;     '(1 2 3)      l'apostrofo dice "non valutare, prendi cosi'"
;;     (list 1 2 3)  costruisce la lista valutando gli argomenti
;;
;;  Differenza chiave:
;;     '(1 (+ 2 3))    -->  (1 (+ 2 3))   <- NON valuta il +
;;     (list 1 (+ 2 3)) -->  (1 5)         <- valuta il +
;; ------------------------------------------------------------
(format t "~a~%" '(1 2 3))
(format t "~a~%" (list 1 (+ 2 3) "ciao"))


;; ------------------------------------------------------------
;;  2. Le tre operazioni FONDAMENTALI
;; ------------------------------------------------------------
;;     (first  lst)  o  (car lst)   -> primo elemento
;;     (rest   lst)  o  (cdr lst)   -> tutto tranne il primo
;;     (cons  x lst)                -> aggiunge x in testa
;;
;;  Nota storica: CAR e CDR sono nomi criptici degli anni '60,
;;  ma LI TROVERAI OVUNQUE nel codice Lisp reale.
;; ------------------------------------------------------------
(format t "first  di (10 20 30) = ~a~%" (first  '(10 20 30)))  ; 10
(format t "rest   di (10 20 30) = ~a~%" (rest   '(10 20 30)))  ; (20 30)
(format t "cons 0 (1 2 3)       = ~a~%" (cons 0 '(1 2 3)))     ; (0 1 2 3)


;; ------------------------------------------------------------
;;  3. Navigare nella lista
;; ------------------------------------------------------------
;;  Per prendere il secondo elemento: first del rest.
;;     (first (rest lst))  oppure  (second lst)
;;  Esistono: second, third, ..., nth, last, length.
;; ------------------------------------------------------------
(defvar *numeri* '(10 20 30 40 50))

(format t "lunghezza = ~a~%" (length *numeri*))   ; 5
(format t "secondo   = ~a~%" (second *numeri*))   ; 20
(format t "terzo     = ~a~%" (nth 2 *numeri*))    ; 30  (nth parte da 0!)
(format t "ultimo    = ~a~%" (car (last *numeri*))) ; 50
;;  Attenzione: (last lst) ritorna una LISTA di un elemento,
;;  non l'elemento stesso. Per quello si fa (car (last ...)).


;; ------------------------------------------------------------
;;  4. Unire liste
;; ------------------------------------------------------------
;;     (append lst1 lst2 ...)   concatena
;;     (reverse lst)            inverte
;; ------------------------------------------------------------
(format t "append = ~a~%" (append '(1 2) '(3 4) '(5)))  ; (1 2 3 4 5)
(format t "reverse = ~a~%" (reverse '(1 2 3 4)))        ; (4 3 2 1)


;; ------------------------------------------------------------
;;  5. Esercizi
;; ------------------------------------------------------------

;; --- Esercizio 4.1: terzo elemento ---------------------------
(defun terzo (lst)
  "Restituisce il terzo elemento di LST."
  (third lst))

(format t "terzo di (a b c d) = ~a~%" (terzo '(a b c d)))


;; --- Esercizio 4.2: somma-testa-coda -------------------------
;;  Data una lista di almeno 2 numeri, somma primo e ultimo.
(defun somma-testa-coda (lst)
  (+ (first lst) (car (last lst))))

(format t "somma-testa-coda (3 1 4 1 5 9) = ~a~%"
        (somma-testa-coda '(3 1 4 1 5 9)))


;; --- Esercizio 4.3: e' vuota? --------------------------------
;;  (null lst) restituisce T se lst e' NIL, altrimenti NIL.
(format t "(null '())    = ~a~%" (null '()))    ; T
(format t "(null '(a))   = ~a~%" (null '(a)))   ; NIL


;; ------------------------------------------------------------
;;  6. Pensare "per coppie" (cons cells)
;; ------------------------------------------------------------
;;  In realta' una lista (1 2 3) e' una catena di "coppie":
;;        (1 . (2 . (3 . NIL)))
;;  CONS costruisce una di queste coppie.
;;  Capirlo ti salvera' la vita quando studierai la ricorsione.
;; ------------------------------------------------------------
