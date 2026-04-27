;; ============================================================
;;  MEDIO 1 - Funzioni di ordine superiore
;; ============================================================
;;
;;  Una funzione e' di ORDINE SUPERIORE se:
;;    - accetta un'altra funzione come argomento, oppure
;;    - ne RESTITUISCE una.
;;
;;  In Lisp le funzioni sono "cittadini di prima classe":
;;  puoi passarle in giro come qualsiasi altro valore.
;; ============================================================


;; ------------------------------------------------------------
;;  1. Riferirsi a una funzione:  #'nome
;; ------------------------------------------------------------
;;  Common Lisp ha due "namespace" separati: uno per le variabili,
;;  uno per le funzioni. Per prelevare l'OGGETTO-funzione si usa
;;  la sintassi  #'nome  (equivalente a  (function nome)).
;;
;;  Poi per CHIAMARE un oggetto-funzione si usa FUNCALL o APPLY.
;; ------------------------------------------------------------
(defun raddoppia (x) (* 2 x))

(format t "~a~%" (funcall #'raddoppia 21))   ; 42
(format t "~a~%" (apply   #'+ '(1 2 3 4)))   ; 10

;;  FUNCALL: gli argomenti li scrivi uno per uno.
;;  APPLY:   l'ultimo argomento DEVE essere una lista di argomenti.


;; ------------------------------------------------------------
;;  2. MAPCAR: applica una funzione a ogni elemento
;; ------------------------------------------------------------
;;     (mapcar #'f '(a b c))  ->  (f(a) f(b) f(c))
;; ------------------------------------------------------------
(format t "~a~%" (mapcar #'raddoppia '(1 2 3 4)))   ; (2 4 6 8)
(format t "~a~%" (mapcar #'1+        '(10 20 30)))  ; (11 21 31)

;;  MAPCAR puo' prendere PIU' liste, a patto di dare una funzione
;;  che accetta altrettanti argomenti.
(format t "~a~%" (mapcar #'+ '(1 2 3) '(10 20 30)))  ; (11 22 33)


;; ------------------------------------------------------------
;;  3. REDUCE: "riduci" una lista a un solo valore
;; ------------------------------------------------------------
;;     (reduce #'f lista)           combina da sinistra
;;     (reduce #'f lista :initial-value v)
;; ------------------------------------------------------------
(format t "somma = ~a~%" (reduce #'+ '(1 2 3 4 5)))             ; 15
(format t "max   = ~a~%" (reduce #'max '(3 7 2 9 1)))           ; 9
(format t "concat= ~a~%" (reduce (lambda (acc x)
                                   (concatenate 'string acc x))
                                 '("ab" "cd" "ef")
                                 :initial-value ""))             ; "abcdef"


;; ------------------------------------------------------------
;;  4. REMOVE-IF / REMOVE-IF-NOT: filtrare
;; ------------------------------------------------------------
;;  In altri linguaggi si chiama "filter". In Common Lisp:
;;     (remove-if     #'pred lst) -> tiene gli elementi per cui pred e' FALSO
;;     (remove-if-not #'pred lst) -> tiene gli elementi per cui pred e' VERO
;; ------------------------------------------------------------
(format t "pari   = ~a~%" (remove-if-not #'evenp '(1 2 3 4 5 6)))  ; (2 4 6)
(format t "non-0  = ~a~%" (remove-if     #'zerop '(0 1 0 2 0 3)))  ; (1 2 3)


;; ------------------------------------------------------------
;;  5. FIND / POSITION / COUNT / SOME / EVERY
;; ------------------------------------------------------------
(format t "find   = ~a~%" (find-if   #'evenp '(1 3 5 4 7)))   ; 4
(format t "pos    = ~a~%" (position  4       '(1 3 5 4 7)))   ; 3
(format t "count  = ~a~%" (count-if  #'evenp '(1 2 3 4 5 6))) ; 3
(format t "some   = ~a~%" (some   #'evenp '(1 3 5)))          ; NIL
(format t "every  = ~a~%" (every  #'plusp '(1 2 3)))          ; T


;; ------------------------------------------------------------
;;  6. Restituire una funzione
;; ------------------------------------------------------------
;;  Funzione che COSTRUISCE una funzione:
(defun moltiplicatore (n)
  "Restituisce una funzione che moltiplica per N."
  (lambda (x) (* n x)))

(defvar *triplica* (moltiplicatore 3))
(format t "~a~%" (funcall *triplica* 10))   ; 30
(format t "~a~%" (funcall (moltiplicatore 5) 4))  ; 20

;;  Qui stiamo usando una CLOSURE: la lambda "si ricorda" di N.
;;  Nella prossima lezione vediamo in dettaglio.


;; ------------------------------------------------------------
;;  7. Esercizi
;; ------------------------------------------------------------

;; --- Es. 1.1: somma dei quadrati dei numeri pari -------------
(defun somma-quadrati-pari (lst)
  (reduce #'+
          (mapcar (lambda (x) (* x x))
                  (remove-if-not #'evenp lst))))

(format t "~a~%" (somma-quadrati-pari '(1 2 3 4 5)))   ; 4+16 = 20


;; --- Es. 1.2: compose ----------------------------------------
;;  Componi due funzioni:  (compose f g) x = f(g(x))
(defun compose (f g)
  (lambda (x) (funcall f (funcall g x))))

(defvar *quadrato-piu-uno* (compose #'1+ (lambda (x) (* x x))))
(format t "~a~%" (funcall *quadrato-piu-uno* 5))   ; 26


;; --- Es. 1.3: conta le parole di lunghezza >= N --------------
(defun conta-lunghe (n parole)
  (count-if (lambda (p) (>= (length p) n)) parole))

(format t "~a~%"
        (conta-lunghe 4 '("ciao" "re" "lisp" "e" "meraviglioso")))
;;  "ciao"(4), "lisp"(4), "meraviglioso"(12)  -> 3
