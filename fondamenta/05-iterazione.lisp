;; ============================================================
;;  LEZIONE 5 - Iterazione: dolist, dotimes, loop
;; ============================================================
;;
;;  In Lisp ci sono due modi per "ripetere":
;;    1. ricorsione (prossima lezione)
;;    2. costrutti iterativi: DOLIST, DOTIMES, LOOP
;;
;;  Qui vediamo il secondo. Piu' semplice da leggere quando
;;  devi solo "scorrere" qualcosa.
;; ============================================================


;; ------------------------------------------------------------
;;  1. DOTIMES  -->  ripeti N volte
;; ------------------------------------------------------------
;;     (dotimes (var N)  corpo)    var va da 0 a N-1
;;
;;     (dotimes (var N risultato)  corpo)
;;        dopo il ciclo, valuta e ritorna 'risultato'
;; ------------------------------------------------------------
(dotimes (i 5)
  (format t "giro numero ~a~%" i))   ; stampa 0,1,2,3,4


;; ------------------------------------------------------------
;;  2. DOLIST  -->  scorri una lista elemento per elemento
;; ------------------------------------------------------------
;;     (dolist (var lista)  corpo)
;;     (dolist (var lista risultato)  corpo)
;; ------------------------------------------------------------
(dolist (nome '("Anna" "Marco" "Luca"))
  (format t "Ciao, ~a!~%" nome))


;; ------------------------------------------------------------
;;  3. Accumulare un risultato
;; ------------------------------------------------------------
;;  La tecnica classica: una variabile ESTERNA al ciclo,
;;  che aggiorni dentro il corpo con SETF (assegnamento).
;; ------------------------------------------------------------
(defun somma-lista (lst)
  "Somma tutti i numeri di LST."
  (let ((totale 0))
    (dolist (n lst totale)        ; quando finisce, ritorna 'totale'
      (setf totale (+ totale n)))))

(format t "somma (1 2 3 4 5) = ~a~%" (somma-lista '(1 2 3 4 5)))  ; 15


;; ------------------------------------------------------------
;;  4. LOOP  -->  il coltellino svizzero
;; ------------------------------------------------------------
;;  LOOP ha una mini-lingua sua. Non spaventarti: ne vediamo
;;  le 4-5 forme che coprono il 90% dei casi.
;; ------------------------------------------------------------

;;  4.1  Contatore classico
(loop for i from 1 to 5 do
      (format t "i = ~a~%" i))          ; 1..5

;;  4.2  Salto (by)
(loop for i from 0 to 10 by 2 do
      (format t "pari: ~a~%" i))        ; 0,2,4,6,8,10

;;  4.3  Su una lista
(loop for x in '(10 20 30) do
      (format t "x = ~a~%" x))

;;  4.4  COLLECT: costruisce automaticamente una lista risultato
(defvar *quadrati*
  (loop for i from 1 to 5 collect (* i i)))
(format t "quadrati = ~a~%" *quadrati*)    ; (1 4 9 16 25)

;;  4.5  SUM: accumula una somma
(format t "somma 1..100 = ~a~%"
        (loop for i from 1 to 100 sum i))   ; 5050


;; ------------------------------------------------------------
;;  5. Quale uso quando?
;; ------------------------------------------------------------
;;     - devi fare N iterazioni -> DOTIMES
;;     - devi scorrere una lista per effetto collaterale -> DOLIST
;;     - devi COSTRUIRE una lista/somma/massimo -> LOOP con collect/sum/...
;;     - caso complicato (piu' variabili, condizioni) -> LOOP
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  6. Esercizi
;; ------------------------------------------------------------

;; --- Esercizio 5.1: fattoriale iterativo ---------------------
(defun fattoriale (n)
  "Fattoriale di N calcolato in modo iterativo."
  (let ((r 1))
    (dotimes (i n r)
      (setf r (* r (1+ i))))))         ; 1+ e' "aggiungi 1"

(format t "5! = ~a~%" (fattoriale 5))  ; 120


;; --- Esercizio 5.2: conta-pari -------------------------------
(defun conta-pari (lst)
  "Quanti numeri pari ci sono in LST?"
  (let ((c 0))
    (dolist (n lst c)
      (when (evenp n)                  ; evenp = "e' pari?"
        (incf c)))))                   ; incf = "incrementa di 1"

(format t "pari in (1 2 3 4 5 6) = ~a~%" (conta-pari '(1 2 3 4 5 6)))


;; --- Esercizio 5.3: massimo con LOOP -------------------------
(defun massimo (lst)
  (loop for x in lst maximize x))

(format t "max di (3 7 2 9 1) = ~a~%" (massimo '(3 7 2 9 1)))
