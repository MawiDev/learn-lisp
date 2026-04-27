;; ============================================================
;;  LEZIONE 2 - Condizionali (if / when / unless / cond)
;; ============================================================

;; ------------------------------------------------------------
;;  1. VERO e FALSO in Lisp
;; ------------------------------------------------------------
;;  - L'UNICO valore falso e':   NIL    (che e' anche la lista vuota '())
;;  - TUTTO il resto e' vero.    Per convenzione si usa   T   per "vero".
;;
;;  Quindi:  0, "", 'ciao, 42  sono TUTTI veri.  Solo NIL e' falso.
;; ------------------------------------------------------------

;; ------------------------------------------------------------
;;  2. IF  -->  (if CONDIZIONE RAMO-SE-VERO RAMO-SE-FALSO)
;; ------------------------------------------------------------
(defun absval (x)
  "Valore assoluto di X."
  (if (< x 0)
      (- x)          ; ramo THEN : nega
      x))            ; ramo ELSE : lascia cosi'

(format t "absval(-7) = ~a~%" (absval -7))
(format t "absval( 3) = ~a~%" (absval 3))

;; ------------------------------------------------------------
;;  3. WHEN / UNLESS  -->  scorciatoie quando c'e' un solo ramo
;; ------------------------------------------------------------
;;  (when  C corpo...)  =  (if C (progn corpo...) nil)
;;  (unless C corpo...) =  (if C nil (progn corpo...))
;; ------------------------------------------------------------
(defun saluta-se-maggiorenne (eta)
  (when (>= eta 18)
    (format t "Benvenuto, hai ~a anni.~%" eta)))

(saluta-se-maggiorenne 25)
(saluta-se-maggiorenne 12)   ; non stampa nulla

;; ------------------------------------------------------------
;;  4. COND  -->  catena di if/else-if/else, la forma piu' leggibile
;; ------------------------------------------------------------
;;  (cond (TEST1 risultato1)
;;        (TEST2 risultato2)
;;        ...
;;        (t     default))      ; t = "sempre vero" = else finale
;; ------------------------------------------------------------
(defun classifica (n)
  "Classifica un numero come negativo, zero o positivo."
  (cond ((< n 0) "negativo")
        ((= n 0) "zero")
        (t       "positivo")))

(format t "classifica(-4) = ~a~%" (classifica -4))
(format t "classifica( 0) = ~a~%" (classifica 0))
(format t "classifica( 9) = ~a~%" (classifica 9))

;; ------------------------------------------------------------
;;  Nota sullo STILE DI INDENTAZIONE:
;;  in Lisp NON conta per il parser (conta solo la parentesi),
;;  ma conta MOLTISSIMO per chi legge. Regola pratica:
;;  gli argomenti si allineano sotto il primo argomento.
;; ------------------------------------------------------------
