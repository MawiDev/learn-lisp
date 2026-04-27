;; ============================================================
;;  LEZIONE 1 - Fondamenta di Common Lisp
;; ============================================================
;;
;;  Regola d'oro:  (operatore arg1 arg2 ...)
;;  - niente virgole tra argomenti
;;  - niente operatori infissi: si scrive  (+ 2 3), non 2+3
;;  - il ';' apre un commento fino a fine riga
;; ============================================================

;; --- 1. Stampa a schermo ---------------------------------------
(format t "Hello, world!~%")   ; ~% = newline

;; --- 2. Definire una funzione con DEFUN ------------------------
;; Sintassi:  (defun NOME (PARAMETRI) "docstring opzionale" CORPO)
(defun sum (a b)
  "Restituisce la somma di A e B."
  (+ a b))                      ; l'ULTIMA espressione e' il valore di ritorno

;; --- 3. Chiamare la funzione -----------------------------------
(format t "sum(2,2) = ~a~%" (sum 2 2))
(format t "sum(10, 32) = ~a~%" (sum 10 32))


;; --- Esercizio 1.1 : square ------------------------------------
(defun square (x)
  "Restituisce il quadrato di X."
  (* x x))

;; --- Esercizio 1.2 : hello -------------------------------------
;; NOTA: per inserire 'nome' nella stringa serve la direttiva ~a.
(defun hello (nome)
  "Stampa un saluto personalizzato."
  (format t "Ciao, ~a!~%" nome))

;; --- Esercizio 1.3 : average (nome corretto in inglese) --------
(defun average (a b c)
  "Restituisce la media aritmetica di A, B, C."
  (float (/ (+ a b c) 3)))

;; --- Chiamate corrette -----------------------------------------
;; Ricorda: la '(' va PRIMA del nome della funzione.
;; (square 4)  --> giusto
;; (square(4)) --> SBAGLIATO
(format t "square(4)      = ~a~%" (square 4))
(hello "Riccardo")
(format t "average(2,4,5) = ~a~%" (average 2 4 5))

;; --- Esercizio 1.4 : tipi --------------------------------------
;; (+ 1 2 "3") fallisce perche' '+' richiede numeri, non stringhe.
;; Prova a togliere il commento e vedrai l'errore:
;; (+ 1 2 "3")

