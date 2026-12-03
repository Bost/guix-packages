;;; The two `(guix monads)'-based command-composition pipelines used by
;;; the scm-bin CLI utilities: a plain shell-command monad and a
;;; command-sequencing monad with a dry-run variant.

(define-module (bost common monad)
  #:use-module (bost common core)
  #:use-module ((bost common exec) #:select (wait-status->exit-code))
  #:use-module (bost common plist)
  #:use-module (guix monads)       ; bind, return, define-monad

  #:export (
            compose-commands
            compose-commands-dry-run
            compose-shell-commands
            compose-commands-guix-shell
            compose-commands-guix-shell-dry-run
            guix-shell-command-failure
            ))

(define m (module-name-for-logging))

(define-inlinable (pipe-return params)
  (list
   ;; Return code signaling that some hypothetical previous command terminated
   ;; successfully.
   0
   ;; String containing the parameters of the next command
   params))

(define-inlinable (pipe-bind mv mf)
  (let* [(mv-retcode (plist-get mv #:retcode))]
    (if (zero? mv-retcode)
        (mf (plist-get mv #:results))
        (begin
          (error-command-failed m (format #f "mv-retcode: ~a" mv-retcode))
          mv))))

;; See guix/common/utils.scm
(define-monad compose-shell-commands
  (bind pipe-bind)
  (return pipe-return))

(define-inlinable (guix-shell-return lst-params)
  (list
   ;; Return code signaling that some hypothetical previous command terminated
   ;; successfully.
   ;; copy-file, delete-file return *unspecified*
   lst-params  ;; output returned by some previous command
   ;; String containing the parameters of the next command
   lst-params))

(define (guix-shell-command-failure command status)
  "Return a pipeline failure with COMMAND and its exit code, or #f on success.
STATUS is the wait status returned by system* or close-pipe."
  (let ((code (wait-status->exit-code status)))
    (and (not (zero? code)) (list 'command-failed command code))))

(define (guix-shell-command-failure? value)
  (and (pair? value) (eq? (car value) 'command-failed)))

(define-inlinable (guix-shell-bind mv mf)
  (cond
   ((guix-shell-command-failure? mv) mv)
   ((and (list? mf) (equal? (car mf) 'override-mv))
    (guix-shell-return (cdr mf)))
   ((equal? (car mv) (cadr mv))
    (let ((params (cadr mv)))
      (format #t "~s… " `(,mf ,params))
      (let ((result (mf params)))
        (if (guix-shell-command-failure? result)
            result
            (begin
              (format #t "done\n")
              (guix-shell-return '()))))))
   (else
    (error-command-failed m)
    mv)))

(define-inlinable (guix-shell-dry-run-bind mv mf)
  "Does NOT contain (mf lst-params)"
  ;; (format #t "\n")
  ;; (format #t "mv: ~a\n" mv)
  ;; (format #t "mf: ~a; (list? mf): ~a\n" mf (list? mf))
  (if (and (list? mf) (equal? (car mf) 'override-mv))
      (begin
        ;; (format #t "mf: (cdr mf): ~a\n" (cdr mf))
        (guix-shell-return (cdr mf)))
      (let* [(lst-output-of-previous-cmd (car mv))
             (lst-params (cadr mv))]
        (if (equal? lst-output-of-previous-cmd lst-params)
            (begin
              (format #t "~s… " `(,mf ,lst-params))
              ;; (format #t "~s…\n" `(,mf ,lst-params))
              ;; (mf lst-params)
              ;; (format #t "~s… done\n" `(,mf ,lst-params))
              (format #t "done\n")
              ;; enforce manual command params specification by returning an
              ;; empty list
              (guix-shell-return '()))
            (begin
              (error-command-failed m)
              mv)))))

(define-monad compose-commands-dry-run
  (bind guix-shell-dry-run-bind)
  (return guix-shell-return))

(define-monad compose-commands
  (bind guix-shell-bind)
  (return guix-shell-return))

;; Keep the previous monad names available to older callers.
(define-syntax compose-commands-guix-shell
  (lambda (stx)
    (syntax-case stx ()
      ((_ method) #'(compose-commands method))
      (_ #'compose-commands))))

(define-syntax compose-commands-guix-shell-dry-run
  (lambda (stx)
    (syntax-case stx ()
      ((_ method) #'(compose-commands-dry-run method))
      (_ #'compose-commands-dry-run))))
