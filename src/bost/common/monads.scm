;;; The two `(guix monads)'-based command-composition pipelines used by
;;; the scm-bin CLI utilities: a plain shell-command monad and a
;;; command-sequencing monad with a dry-run variant.

(define-module (bost common monads)
  #:use-module (bost common core)
  #:use-module ((bost common exec) #:select (wait-status->exit-code))
  #:use-module (bost common plist)
  #:use-module (guix monads))     ; bind, return, define-monad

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
(export compose-shell-commands)

(define-inlinable (guix-shell-return lst-params)
  (list
   ;; Return code signaling that some hypothetical previous command terminated
   ;; successfully.
   ;; copy-file, delete-file return *unspecified*
   lst-params  ;; output returned by some previous command
   ;; String containing the parameters of the next command
   lst-params))

(define-public (guix-shell-command-failure command status)
  "Return a pipeline failure with COMMAND and its exit code, or #f on success.
STATUS is the wait status returned by system* or close-pipe."
  (let ((code (wait-status->exit-code status)))
    (and (not (zero? code)) (list 'command-failed command code))))

(define (guix-shell-command-failure? value)
  (and (pair? value) (eq? (car value) 'command-failed)))

(define (step-label mf params)
  "The progress label of the step MF with its PARAMS, or #f when MF is an
anonymous procedure. Such a step reports itself, if at all, e.g. by printing
the command it runs.
(step-label (lambda (_) #t) '())       ;=> #f
(define (mdelete-file lst) lst)
(step-label mdelete-file '())          ;=> \"mdelete-file\"
(step-label mdelete-file (list \"a\"))   ;=> \"mdelete-file (\\\"a\\\")\""
  (let ((name (procedure-name mf)))
    (and name
         (if (null? params)
             (format #f "~a" name)
             (format #f "~a ~s" name params)))))

(define-inlinable (guix-shell-bind mv mf)
  (cond
   ((guix-shell-command-failure? mv) mv)
   ((and (list? mf) (equal? (car mf) 'override-mv))
    (guix-shell-return (cdr mf)))
   ((equal? (car mv) (cadr mv))
    (let* ((params (cadr mv))
           (label (step-label mf params)))
      (when label (format #t "~a… " label))
      (let ((result (mf params)))
        (if (guix-shell-command-failure? result)
            result
            (begin
              (when label (format #t "done\n"))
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
              (format #t "~a… " (or (step-label mf lst-params) "(anonymous step)"))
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
(export compose-commands compose-commands-dry-run)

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

(export compose-commands-guix-shell compose-commands-guix-shell-dry-run)
