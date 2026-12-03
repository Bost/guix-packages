;;; This module is required by some of the scm-bin CLI utilities. The output of
;;; the `format' will also appear in the console such a utility is executed.

;; TODO create a package installable by `guix install my=utils`
;; See: jaro the resource opener - an alternative to xdg-open
;; https://github.com/isamert/jaro/blob/master/jaro
;; See `guile-build-system'

;; https://github.com/daviwil/dotfiles/tree/master/.config/guix
;; Also (examples)
;; (use-service-modules nix)
;; (use-service-modules desktop xorg)
;; (use-package-modules certs)
;; (use-package-modules shells)

(define-module (bost common utils)
  #:use-module (bost common srfi-1-smart)
  #:use-module (bost common core)
  #:use-module (bost common boolean)
  #:use-module (bost common list)
  #:use-module (bost common plist)
  #:use-module (bost common string)
  #:use-module (bost common environment)
  #:use-module (bost common exec)
  #:use-module (bost common file-system)
  #:use-module (bost common prompt)
  #:use-module (bost common monads)
  #:use-module (bost common pretty-print)
  #:use-module (bost common guix)
  #:use-module (bost common guix-shell)
  #:re-export
  (
   ;; (bost common srfi-1-smart)
   smart-first
   smart-last
   smart-second
   smart-third
   smart-fourth
   smart-fifth
   smart-take
   smart-drop
   smart-length
   smart-append

   ;; (bost common core)
   cnt
   partial
   comp
   juxt
   conjoin
   empty?
   boolean
   my-warn
   my=warn ; alias of my-warn
   module-name-for-logging
   true?
   false?
   unspecified-or-empty-or-false?
   dbg
   dbg-exec
   error-command-failed
   syntax->list
   inc
   timestamp
   print-lines
   die
   msgmty
   msgerr
   msgwrn
   msginf
   msgdbg
   def
   def-public
   def*
   def*-public
   evaluating-module
   if-let
   if-not
   module-evaluated
   testsymb
   testsymb-trace
   dbgfmt
   trc
   tracing-enabled?
   tracing-procedures
   log-prefix-style
   fmt
   and*
   or*
   binding-origin
   procedure-location

   ;; (bost common boolean)
   boolean=
   boolean<>
   boolean<
   boolean<=
   boolean>
   boolean>=

   ;; (bost common list)
   rflatten
   s+
   s-
   sx
   drop-right
   drop-left
   flatten
   ensure-list
   some
   every?
   not-any?
   not-every?
   some-true?
   every-true?
   interpose
   combine
   interleave
   take-smart
   drop-smart
   take-last
   take-last-smart
   drop-last
   drop-last-smart
   butlast
   butlast-smart
   cartesian
   member?
   map-indexed
   nonempty-dotted-list?
   flat-list-cond
   list=eq?
   list=eqv?
   list=equal?
   find-duplicates
   list-of-lists?
   exactly-one

   ;; (bost common plist)
   get-keys
   plist-get
   plist-get-in
   reorder-plist
   plist-set
   plist-update-in
   plist-set!
   get-keywords
   plist?
   alist->plist
   plist-keys
   plist-vals
   get-keyworded-vals
   remove-all-elements
   get-non-keyworded-vals
   keyworded-plist?
   sort-by

   ;; (bost common string)
   str
   blank?
   ends-with?
   has-substring?
   has-suffix?
   keyword->string
   non-empty-string?
   padding-string
   pr-str
   pr-str-with-quote
   scheme-literal
   smart-split-string
   split-on-whitespace
   split-string
   str-join
   string-in?
   string-qchecksum
   string-split-whitespace
   trim-trailing-newlines
   url?

   ;; (bost common environment)
   env-or-default
   required-getenv
   required-non-empty-getenv
   setenv-default!
   split-environment-list

   ;; (bost common exec)
   contains--gx-dry-run?
   exec-or-dry-run
   exec-system*
   exec-or-dry-run-new
   exec-system*-new
   read-all
   read-all-sexprs
   read-all-syntax
   read-all-strings
   cmd->string
   exec-background
   exec-foreground
   exec-system
   exec-with-error-to-string
   exec
   call-with-stderr-to-null
   exec-argv
   exec-argv-result
   exec-argv-first-line
   exec-argv-success?
   exec-argv-or-die
   exec-argv-last-line-or-die
   sh-or-die
   git-current-branch
   exec-argv-stdout-to-file
   exec-argv-stdin-from-file
   argv-after-etc-profile
   wait-status->exit-code
   run-command
   analyze-pids-flag-variable
   analyze-pids-call/cc
   compute-cmd
   escape-single-quotes

   ;; (bost common file-system)
   canonicalize-existing-path
   cleanup-temporary-directory!
   dbus-session-socket-path
   directory?
   ethernet-cable-plugged?
   executable-file?
   files-in
   home-path
   make-timestamped-dir!
   get-ethernet-interfaces
   make-private-temporary-directory
   mcopy-file
   mdelete-file
   mktmpfile
   mounted-usb-devices
   mounted-with-option?
   path
   path-exists?
   path-join
   readable-file?
   regular-file?
   safe-overwrite
   safe-write-append
   sha1-file
   sha1-string
   socket?
   writeable-usb-mounted?

   ;; (bost common prompt)
   answered?
   yes?
   proceed?
   accept-or-exit

   ;; (bost common monads)
   compose-commands
   compose-commands-dry-run
   compose-shell-commands
   compose-commands-guix-shell
   compose-commands-guix-shell-dry-run

   ;; (bost common pretty-print)
   pretty-print->string
   pretty-print-with-comments->string
   source->string
   list->multiline-string

   ;; (bost common guix)
   package-output-paths

   ;; (bost common guix-shell)
   guix-preserve-exact
   guix-share
   guix-share-as
   guix-expose
   guix-expose-as
   guix-expose-if-exists
   guix-share-if-exists
   guix-share-as-if-exists
   guix-share-existing-directory
   guix-share-existing-directory-as
   guix-expose-readable-file
   guix-expose-existing-directory
   guix-expose-existing-path
   ))
