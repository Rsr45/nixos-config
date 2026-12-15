;; -*- lexical-binding: t; -*-

;; straight.el
(setq package-enable-at-startup nil)

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(straight-use-package 'use-package)
(setq straight-use-package-by-default t)

;; evil - Vim Mode
(use-package goto-chg
  :demand t)

(use-package evil
  :demand t
  :init
  (setq evil-want-C-u-scroll t
        evil-want-C-i-jump t
        evil-vsplit-window-right t
        evil-split-window-below t
        evil-undo-system 'undo-redo)
  (setq evil-want-keybinding nil) ; evil-collection
  :config
  (evil-mode 1))

(unless (display-graphic-p)
  (require 'evil-terminal-cursor-changer)
  (evil-terminal-cursor-changer-activate))

(use-package evil-collection
  :demand t
  :after evil
  :custom
  (evil-collection-setup-minibuffer t)
  :config
  (evil-collection-init)
  (setq evil-collection-binding-overrides
        '((history-previous     :state normal :key "C-p")
          (history-next         :state normal :key "C-n")
          (completion-previous  :state insert :key "C-p")
          (completion-next      :state insert :key "C-n"))))

(use-package evil-set-option
  :ensure t
  :straight (evil-set-option
             :fetcher github
             :repo "FrostyX/evil-set-option"
             :branch "main")
  :config
  (evil-set-option-mode))

(use-package evil-surround
  :ensure t
  :config
  (global-evil-surround-mode 1))

;; flash.el --- navigation
(use-package flash
  :demand t
  :after evil
  :commands (flash-jump flash-jump-continue flash-action flash-action-undo
                        flash-treesitter)
  :custom
  (flash-labels "strdnaei")
  (flash-label-uppercase nil)     ; double available labels (a-z + A-Z)
  (flash-autojump nil)            ; auto-jump when single match
  (flash-multi-window t)
  (flash-backdrop t)          ; no dimming
  (flash-rainbow nil)             ; colorful labels
  (flash-highlight-matches t)
  (flash-label-position 'overlay)
  (flash-char-jump-labels t)    ; labels on f/t/F/T matches
  (flash-nohlsearch t)          ; clear highlight after jump
  :init
  (with-eval-after-load 'evil
    (require 'flash-evil)
    (flash-evil-setup t))  ; t = also set up f/t/F/T char motions
  )

;; opts
(menu-bar-mode -1)
(scroll-bar-mode -1)
(tool-bar-mode -1)
(set-charset-priority 'unicode)
(setq locale-coding-system 'utf-8
      coding-system-for-read 'utf-8
      coding-system-for-write 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(set-selection-coding-system 'utf-8)
(prefer-coding-system 'utf-8)
(setq default-process-coding-system '(utf-8-unix . utf-8-unix))
(recentf-mode 1)
(add-to-list 'recentf-exclude "dired-dups-")
(setq blink-cursor-mode nil)
(setq tab-always-indent nil
      indent-tabs-mode t)
(setq display-line-numbers-type 'relative) ; set relative ln
(line-number-mode 1)
(column-number-mode 1)
(display-line-numbers-mode 1)
(global-display-line-numbers-mode 1)
(setq whitespace-style '(face
                         trailing
                         tabs
                         space-before-tab
                         tab-mark
                         lines-tail))
(whitespace-mode 1)
(global-whitespace-mode 1)

;; (use-package openbsd-knf-style
;;   :straight (openbsd-knf-style
;;              :type git
;;              :host github
;;              :repo "hogand/openbsd-knf-emacs")
;;   :config
;;   (c-add-style "OpenBSD" openbsd-knf-style)
;;   (setq c-default-style '((c-mode . "OpenBSD")))
;;   ;; (setq c-default-style
;;   ;;       '((c-mode . "OpenBSD")
;;   ;;         (other . "bsd")))
;;   )

(add-hook 'c-mode-common-hook
	  (lambda ()
	    (when (derived-mode-p 'c-mode 'c++-mode 'java-mode)
	      (which-func-mode 1))))

(evil-define-key '(normal visual) 'global (kbd "TAB") 'self-insert-command)
(electric-indent-mode -1)

(require 'which-key)
(with-eval-after-load 'which-key
  (which-key-mode 1))


(setq custom-file (locate-user-emacs-file "custom-vars.el"))
(load custom-file 'noerror 'nomessage)

;; keybindings
(evil-set-leader '(normal visual) (kbd "SPC"))
(evil-define-key 'normal 'global (kbd "C-n") 'evil-next-line)
(evil-define-key 'normal 'global (kbd "C-p") 'evil-previous-line)

;; completion --- keybindings
(global-unset-key (kbd "C-SPC"))
(global-unset-key (kbd "C-@"))
(with-eval-after-load 'corfu
  (evil-define-key '(insert normal) 'global (kbd "C-y") 'corfu-insert)
  )
(evil-define-key '(insert normal) 'global (kbd "C-SPC") 'completion-at-point)
(evil-define-key '(insert normal) 'global (kbd "C-@") 'completion-at-point)

(defun my-dired-toggle-mark ()
  "Allows yaze/ranger/lf like mark/unmarking and supports visual selected files too."
  (interactive)
  (if (use-region-p)
      (let ((beg (region-beginning))
            (end (region-end))
            (all-marked t))
        (save-excursion
          (goto-char beg)
          (while (< (point) end)
            (unless (eq (char-after (line-beginning-position))
                        dired-marker-char)
              (setq all-marked nil))
            (forward-line 1)))
        (if all-marked
            (my-dired-unmark-region-files)
          (my-dired-mark-region-files))
        (when (evil-visual-state-p)
          (evil-exit-visual-state)))
    (if (eq (char-after (line-beginning-position)) dired-marker-char)
        (dired-unmark 1)
      (dired-mark 1))))

;; dired keybinds
;; (with-eval-after-load 'dired
;;   (evil-define-key 'normal dired-mode-map
;;     (kbd "SPC") nil
;;     (kbd "<left>") 'dired-up-directory
;;     (kbd "<right>") 'dired-find-file
;;     (kbd "<up>") nil
;;     (kbd "<down>") nil
;;     (kbd "<up>") 'dired-previous-line
;;     (kbd "<down>") 'dired-next-line
;;     (kbd "k") 'dired-do-kill-lines
;;     (kbd "C-r") 'dired-do-redisplay
;;     (kbd "<mouse-1>") 'dired-find-file
;;     (kbd "<mouse-2>") 'dired-mouse-find-file
;;     (kbd "^") nil
;;     (kbd "-") nil
;;     (kbd "m") 'my-dired-toggle-mark
;;     ;; (kbd "M") 'diredp-mark-region-files
;;     (kbd "u") nil
;;     (kbd "u") 'dired-unmark-all-marks
;;     (kbd "U") nil
;;     ;; (kbd "U") 'revert-buffer
;;     (kbd ";") nil
;;     (kbd "r") nil
;;     (kbd "r") 'dired-do-rename
;;     (kbd "R") nil
;;     (kbd "R") 'wdired-change-to-wdired-mode
;;     ;; (kbd "i") nil
;;     (kbd "a") nil
;;     (kbd ".") nil
;;     (kbd "gs") 'find-file
;;     (kbd ";c") 'consult-zoxide-dired
;;     (kbd ";C") 'consult-zoxide
;;     (kbd ";n") 'dired-get-total-size
;;     (kbd ";d") 'my-dired-dups
;;     (kbd ";s") 'my-kdeconnect-send-dired-files
;;     (kbd "f") nil
;;     ;; (kbd "f") 'my-fd-dired
;;     (kbd "o") nil
;;     (kbd "o") 'dired-omit-mode
;;     )
;;   )

(defun my-dirvish-fd () "Run fd in dir and optionally filter and open in Dired."
       (interactive)
       (let ((current-prefix-arg '(16)))
         (call-interactively #'dirvish-fd)))

(defun my-fd-dired (query) "Filter QUERY and open in Dired."
       (interactive "sSearch: ")
       (let ((directory (dired-current-directory))
             (files
              (split-string
               (shell-command-to-string
                (format "fd --type f %s %s"
                        (shell-quote-argument query)
                        (shell-quote-argument (dired-current-directory))))
               "\n" t)))
         (dired (cons (format "*fd: %s*" query) files))))

(defun dired-get-total-size () "Get total size of marked files."
       (interactive)
       (dired-do-shell-command "du -sh" nil (dired-get-marked-files)))

(defun my-kdeconnect-send-dired-files ()
  "Send regular files from Dired/Dirvish via KDE Connect.
If files are marked, send those; otherwise send the file at point.
Marked files therefore take precedence over the file under the cursor."
  (interactive)
  (unless (derived-mode-p 'dired-mode)
    (user-error "Not in a Dired/Dirvish buffer"))
  (let ((files (dired-get-marked-files nil nil #'file-regular-p)))
    (unless files
      (user-error "No regular files to send"))
    (dolist (file files)
      (kdeconnect-send-file file))
    (message "KDE Connect: sent %d file%s to %s"
             (length files)
             (if (= (length files) 1) "" "s")
             (if kdeconnect-active-device
                 (car kdeconnect-active-device)
               "the active device"))))


(defun my-dired-mark-region-files (&optional unmark-p)
  "Mark all files in the current region.
With non-nil prefix argument, UNMARK-P them instead."
  (interactive "P")
  (let ((beg (min (point) (mark)))
        (end (max (point) (mark)))
        (inhibit-field-text-motion t))
    (setq beg (save-excursion
                (goto-char beg)
                (line-beginning-position))
          end (save-excursion
                (goto-char end)
                (when (and (bolp) (> end beg))
                  (backward-char))
                (line-end-position)))
    (save-excursion
      (goto-char beg)
      (while (<= (point) end)
        (if (dired-get-filename nil t)
            (if unmark-p
                (dired-unmark 1)
              (dired-mark 1))
          (forward-line 1))))))

(defun my-dired-unmark-region-files (&optional mark-p)
  "Unmark all files in the current region.
With non-nil prefix argument, MARK-P them instead."
  (interactive "P")
  (let ((beg (min (point) (mark)))
        (end (max (point) (mark)))
        (inhibit-field-text-motion t))
    (setq beg (save-excursion
                (goto-char beg)
                (line-beginning-position))
          end (save-excursion
                (goto-char end)
                (when (and (bolp) (> end beg))
                  (backward-char))
                (line-end-position)))
    (save-excursion
      (goto-char beg)
      (while (<= (point) end)
        (if (dired-get-filename nil t)
            (if mark-p
                (dired-mark 1)
              (dired-unmark 1))
          (forward-line 1))))))

;;; Dired duplicate finder (clone of the nnn `dups' plugin)

(defvar-local my-dired-dups-directory nil
  "Directory scanned by `my-dired-dups' in the current buffer.")

(defvar-local my-dired-dups-dired-buffer nil
  "Dired buffer that started the current `my-dired-dups' scan.")

(defvar-local my-dired-dups-temp-file nil
  "Temporary file visited by the current `my-dired-dups' buffer.")

(defvar my-dired-dups-font-lock-keywords
  '(("^#.*$" 0 'font-lock-comment-face t))
  "Font-lock keywords for `my-dired-dups-mode'.")

(defun my-dired-dups--md5 (file)
  "Return the MD5 checksum of FILE, or nil if it cannot be computed."
  (condition-case nil
      (car (split-string (car (process-lines "md5sum" "--" file)) " " t))
    (error nil)))

(defun my-dired-dups--candidate-files (dir)
  "Return non-empty regular files under DIR as (FILE . SIZE) conses.
Symbolic links are ignored, matching `find -type f'."
  (let (files)
    (dolist (file (directory-files-recursively dir "" nil t))
      (let* ((attrs (file-attributes file))
             (size (and attrs (file-attribute-size attrs))))
        (when (and size
                   (not (file-symlink-p file))
                   (file-regular-p file)
                   (file-readable-p file)
                   (> size 0))
          (push (cons file size) files))))
    (nreverse files)))

(defun my-dired-dups--find (dir)
  "Return duplicate file groups under DIR.
Each group has the form (MD5 SIZE FILES), where FILES is a sorted
list of absolute file names.  Files are grouped by size first and
then by MD5, like the nnn `dups' plugin."
  (let ((by-size (make-hash-table :test #'eql))
        groups)
    (dolist (candidate (my-dired-dups--candidate-files dir))
      (let ((file (car candidate))
            (size (cdr candidate)))
        (puthash size (cons file (gethash size by-size)) by-size)))
    (maphash
     (lambda (size files)
       (when (> (length files) 1)
         (let ((by-md5 (make-hash-table :test #'equal)))
           (dolist (file files)
             (let ((md5 (my-dired-dups--md5 file)))
               (when md5
                 (puthash md5 (cons file (gethash md5 by-md5)) by-md5))))
           (maphash
            (lambda (md5 group-files)
              (when (> (length group-files) 1)
                (push (list md5 size
                            (sort group-files
                                  (lambda (a b)
                                    (string-collate-lessp
                                     (concat a " d" (number-to-string size))
                                     (concat b " d"
                                             (number-to-string size))))))
                      groups)))
            by-md5))))
     by-size)
    (sort groups
          (lambda (a b)
            (let ((md5-a (nth 0 a))
                  (md5-b (nth 0 b)))
              (if (equal md5-a md5-b)
                  (< (nth 1 a) (nth 1 b))
                (string-collate-lessp md5-a md5-b)))))))

(defun my-dired-dups--insert-list (dir groups)
  "Insert the duplicate overview for DIR and GROUPS."
  (insert "## This is an overview of all duplicate files found.\n"
          "## Comment out the files you wish to remove. You will be given an option to cancel.\n"
          "## Lines with double comments (##) are ignored.\n"
          "## You will have the option to remove the files with force or interactively.\n"
          "\n")
  (dolist (group groups)
    (insert (format "## md5sum: %s size: %d bytes\n"
                    (nth 0 group)
                    (nth 1 group)))
    (dolist (file (nth 2 group))
      (insert "./" (file-relative-name file dir) "\n"))
    (insert "\n")))

(defun my-dired-dups--commented-files (dir)
  "Return files commented out with a single `#' in the current buffer.
Expand relative paths against DIR."
  (let (files)
    (save-excursion
      (goto-char (point-min))
      (while (not (eobp))
        (let ((line (buffer-substring-no-properties
                     (line-beginning-position)
                     (line-end-position))))
          (when (and (not (string-prefix-p "##" line))
                     (string-match "\\`#[ ]*\\(.+\\)\\'" line))
            (push (expand-file-name (match-string 1 line) dir) files)))
        (forward-line 1)))
    (nreverse files)))

(defun my-dired-dups--delete (files dir force)
  "Delete FILES relative to DIR.
When FORCE is non-nil, move each file to the trash.  Otherwise ask
before permanently deleting each file, like `rm -i'."
  (let ((deleted 0)
        (failed 0))
    (dolist (file files)
      (let ((relative (file-relative-name file dir)))
        (condition-case err
            (cond
             ((not (file-exists-p file))
              (setq failed (1+ failed))
              (message "Does not exist: %s" relative))
             (force
              (move-file-to-trash file)
              (setq deleted (1+ deleted)))
             ((y-or-n-p (format "Delete %s? " relative))
              (let ((delete-by-moving-to-trash nil))
                (delete-file file nil))
              (setq deleted (1+ deleted))))
          (error
           (setq failed (1+ failed))
           (message "Could not delete %s: %s"
                    relative (error-message-string err))))))
    (when (or (> deleted 0) (> failed 0))
      (message "Deleted %d file%s%s"
               deleted
               (if (= deleted 1) "" "s")
               (if (> failed 0)
                   (format " (%d failed)" failed)
                 "")))))

(defun my-dired-dups--quit ()
  "Kill the duplicate list and restore the existing Dired window."
  (let ((dired-buffer my-dired-dups-dired-buffer)
        (window (get-buffer-window (current-buffer) t))
        (select-dired nil))
    (set-buffer-modified-p nil)
    (cond
     ((and window
           (> (length (window-list (window-frame window) 'no-mini)) 1))
      ;; The list was shown in a split: close only that window.
      (quit-window t window)
      (setq select-dired t))
     (window
      ;; Only one window: replace the list with Dired.
      (kill-buffer (current-buffer))
      (when (buffer-live-p dired-buffer)
        (switch-to-buffer dired-buffer)
        (setq select-dired t)))
     (t
      ;; The list is not displayed; just kill it.
      (kill-buffer (current-buffer))))
    (when (buffer-live-p dired-buffer)
      (with-current-buffer dired-buffer
        (revert-buffer nil t t))
      (when select-dired
        (let ((dired-window (get-buffer-window dired-buffer)))
          (when dired-window
            (select-window dired-window)))))))

(defun my-dired-dups-cleanup ()
  "Delete the temporary file used by the duplicate list buffer."
  (when (and my-dired-dups-temp-file
             (file-exists-p my-dired-dups-temp-file))
    (ignore-errors (delete-file my-dired-dups-temp-file)))
  (setq-local my-dired-dups-temp-file nil))

(defun my-dired-dups-apply ()
  "Remove files commented out in the duplicate list.
Prompt for confirmation, then for trash versus interactive deletion.
This normally runs from `after-save-hook' after the list is saved."
  (interactive)
  (unless (and (derived-mode-p 'my-dired-dups-mode)
               my-dired-dups-directory)
    (user-error "Not in a duplicate list buffer"))
  (let* ((dir my-dired-dups-directory)
         (files (my-dired-dups--commented-files dir)))
    (if (not (equal (read-string
                     "Remove commented files? (y/n) [default=n]: ")
                    "y"))
        (progn
          (message "Cancelled")
          (my-dired-dups--quit))
      (let ((force (equal
                    (read-string
                     "Remove with force or interactive? (f/i) [default=i]: ")
                    "f")))
        (my-dired-dups--delete files dir force)
        (my-dired-dups--quit)))))

(defun my-dired-dups-cancel ()
  "Cancel the duplicate list and return to Dired."
  (interactive)
  (unless (derived-mode-p 'my-dired-dups-mode)
    (user-error "Not in a duplicate list buffer"))
  (my-dired-dups--quit))

(defun my-dired-dups-after-save ()
  "Continue duplicate removal after saving the list buffer."
  (when (and (derived-mode-p 'my-dired-dups-mode)
             my-dired-dups-directory)
    (condition-case err
        (my-dired-dups-apply)
      ((quit error)
       ;; Keep the buffer modified so saving again retries the prompts.
       (when (derived-mode-p 'my-dired-dups-mode)
         (set-buffer-modified-p t))
       (signal (car err) (cdr err))))))

(define-derived-mode my-dired-dups-mode text-mode "Dired-Dups"
  "Major mode for reviewing duplicate files found by `my-dired-dups'.
Comment out files to remove with a single `#', then save the
buffer with `save-buffer' (\\[save-buffer]), `:w', or `evil-update'.
Use \\[my-dired-dups-cancel] to cancel without saving."
  (setq-local truncate-lines t)
  (setq-local comment-start "# ")
  (setq-local comment-end "")
  (setq-local comment-start-skip "#+ *")
  (setq-local comment-use-syntax nil)
  (setq-local font-lock-defaults '(my-dired-dups-font-lock-keywords t))
  (setq-local backup-inhibited t)
  (auto-save-mode -1)
  (font-lock-mode 1))

;; Saving the buffer runs `my-dired-dups-apply' via `after-save-hook'.
;; (define-key my-dired-dups-mode-map (kbd "C-c C-c") #'my-dired-dups-apply)
(define-key my-dired-dups-mode-map (kbd "C-c C-k") #'my-dired-dups-cancel)

(defun my-dired-dups ()
  "Find non-empty duplicate files below the current Dired directory.
This is a clone of the nnn `dups' plugin.  The scan is recursive
and compares files by size first, then by MD5.  The result is shown
in an editable buffer; comment out files to remove with a single
`#', then save the buffer."
  (interactive)
  (unless (derived-mode-p 'dired-mode)
    (user-error "Not in a Dired/Dirvish buffer"))
  (let* ((dir (file-name-as-directory (expand-file-name default-directory)))
         (dired-buffer (current-buffer)))
    (message "Finding duplicate files in %s..." dir)
    (let* ((groups (my-dired-dups--find dir))
           (temp-file (make-temp-file "dired-dups-" nil ".txt")))
      (with-temp-file temp-file
        (my-dired-dups--insert-list dir groups))
      (let ((buffer (find-file-noselect temp-file)))
        (with-current-buffer buffer
          (my-dired-dups-mode)
          (setq-local default-directory dir)
          (setq-local my-dired-dups-directory dir)
          (setq-local my-dired-dups-dired-buffer dired-buffer)
          (setq-local my-dired-dups-temp-file temp-file)
          (add-hook 'after-save-hook #'my-dired-dups-after-save nil t)
          (add-hook 'kill-buffer-hook #'my-dired-dups-cleanup nil t)
          (goto-char (point-min))
          (font-lock-ensure)
          (rename-buffer "*Dired Duplicates*" t))
        (pop-to-buffer buffer)
        (message "Found %d duplicate group%s; edit, then save to continue."
                 (length groups)
                 (if (= (length groups) 1) "" "s"))))))


(defun my-dired-shift-mark ()
  "Dunno."
  (interactive)
  (if (region-active-p)
      (progn
        (exchange-point-and-mark)
        (my-dired-mark-region-files)
        (deactivate-mark))
    (push-mark-command nil)))

(defun my-dired-shift-mark-combo ()
  "Dunno."
  (interactive)
  (if (region-active-p)
      (my-dired-mark-region-files)
    (my-dired-shift-mark)))


;; default must have keybinds
(evil-define-key 'normal 'global (kbd "C-a") 'mark-whole-buffer)
(global-set-key (kbd "C-S-c") 'evil-yank)
(global-set-key (kbd "C-S-v") 'evil-paste-after)
(evil-define-key 'normal 'global (kbd "<leader>SPC") 'my-consult-fd)
(evil-define-key 'normal 'global (kbd "<leader>ff") 'find-file)
(evil-define-key 'normal 'global (kbd "<leader>fg") 'consult-ripgrep)
(evil-define-key 'normal 'global (kbd "<leader>fs") 'consult-line)
(evil-define-key 'normal 'global (kbd "<leader>fb") 'consult-buffer)
(evil-define-key 'normal 'global (kbd "<leader>fd") 'dirvish) ;dired-jump
(evil-define-key 'normal 'global (kbd "<leader>fD") 'consult-zoxide-dired)
(evil-define-key 'normal 'global (kbd "<leader>fc") 'consult-zoxide)
(evil-define-key 'normal 'global (kbd "<leader>fo") 'open-file-external)
(evil-define-key 'normal 'global (kbd "<down>") 'evil-next-visual-line)
(evil-define-key 'normal 'global (kbd "<up>") 'evil-previous-visual-line)
(evil-define-key 'normal 'global (kbd "<leader>cs") 'evil-update)
(evil-define-key 'normal 'global (kbd "<leader>bd") 'evil-delete-buffer)
(evil-define-key 'normal 'global (kbd "<leader>;") 'execute-extended-command)
(evil-define-key 'normal 'global (kbd "gcc") 'comment-line)
(evil-define-key 'visual 'global (kbd "gc") 'comment-line)
(evil-define-key '(normal visual) 'global (kbd "S") 'flash-jump)
(with-eval-after-load 'vertico
  (define-key vertico-map (kbd "C-<return>") #'next-history-element)
  )
(evil-define-key 'normal 'global (kbd "<leader>cf") 'apheleia-format-buffer)

(use-package apheleia
  :demand t
  :init
  (apheleia-global-mode +1)
  :config
  ;; python
  (setf (alist-get 'python-mode apheleia-mode-alist)
        '(ruff-isort ruff)
        )
  (setf (alist-get 'python-ts-mode apheleia-mode-alist)
        '(ruff-isort ruff)
        )
  ;; nix
  (setf (alist-get 'alejandra apheleia-formatters)
        '("alejandra" "-q" file))
  (setf (alist-get 'nix-mode apheleia-mode-alist) '(alejandra))
  (setf (alist-get 'nix-ts-mode apheleia-mode-alist) '(alejandra))
  )

;; Enable Vertico.
(use-package vertico
  :demand t
  :custom
  (vertico-cycle t) ;; Enable cycling for `vertico-next/previous'
  ;; Option 1: Additional bindings
  (keymap-set vertico-map "M-?" #'minibuffer-completion-help)
  (keymap-set vertico-map "M-RET" #'minibuffer-force-complete-and-exit)
  (keymap-set vertico-map "M-TAB" #'minibuffer-complete)

  ;; Option 2: Replace `vertico-insert' to enable TAB prefix expansion.
  (keymap-set vertico-map "TAB" #'minibuffer-complete)
  :init
  (vertico-mode)
  ;; This works with `file-name-shadow-mode' enabled.  When you are in
  ;; a sub-directory and use, say, `find-file' to go to your home '~/'
  ;; or root '/' directory, Vertico will clear the old path to keep
  ;; only your current input.
  (add-hook 'rfn-eshadow-update-overlay-hook #'vertico-directory-tidy)
  )

;; When you first call `find-file' (C-x C-f by default), you do not
;; need to clear the existing file path before adding the new one.
;; Just start typing the whole path and Emacs will "shadow" the
;; current one.  For example, you are at ~/Documents/notes/file.txt
;; and you want to go to ~/.emacs.d/init.el: type the latter directly
;; and Emacs will take you there.
(file-name-shadow-mode 1)



;; `fzf`
(use-package fzf-native
  :demand t
  :vc (:url "https://github.com/dangduc/fzf-native" :rev :newest))

;; (use-package fussy
;;   :demand t
;;   :config
;;   (fussy-setup-fzf)
;;   (fussy-eglot-setup)
;;   (fussy-company-setup))

;; (use-package hotfuzz
;;   :demand t
;;   )

;; (setq completion-styles
;;       '(fussy
;;         hotfuzz
;;         basic
;;         partial-completion
;;         emacs22))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-pcm-leading-wildcard t)) ;; Emacs 31: partial-completion behaves like substring

(use-package fzf
  :config
  (setq fzf/args "-x --print-query --margin=1,0 --no-hscroll"
        fzf/executable "fzf"
        fzf/git-grep-args "-i --line-number %s"
        ;; command used for `fzf-grep-*` functions
        ;; example usage for ripgrep:
        ;; fzf/grep-command "rg --no-heading -nH"
        fzf/grep-command "grep -nrH"
        ;; If nil, the fzf buffer will appear at the top of the window
        fzf/position-bottom t
        fzf/window-height 15))

(evil-define-key 'normal 'global (kbd "<leader>SPC") 'project-find-file)

(use-package corfu
  :demand t
  :custom
  (corfu-cycle t)                ;; Enable cycling for `corfu-next/previous'
  (corfu-preselect 'prompt)      ;; Preselect the prompt

  :init
  (global-corfu-mode)
  ;; (corfu-mouse-mode)
  (corfu-popupinfo-mode)
  ;; Enable optional extension modes:
  ;; (corfu-history-mode)
  :config
  (keymap-unset corfu-map "RET")
  (setq corfu-auto t
        corfu-auto-delay 0.2
        corfu-auto-trigger "." ;; Custom trigger characters
        corfu-quit-no-match 'separator) ;; or t
  )


;; -- not needed in emacs31 --
;; (straight-use-package
;;  '(corfu-terminal
;;    :type git
;;    :repo "https://codeberg.org/akib/emacs-corfu-terminal.git"))
;;
;; (unless (display-graphic-p)
;;   (corfu-terminal-mode +1))

;; Example configuration for Consult
(use-package consult
  :demand t
  :init
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)

  :config
  (setq consult-preview-key 'any)
  )

;; Enable rich annotations using the Marginalia package
(use-package marginalia
  :demand t
  ;; The :init section is always executed.
  :init
  (marginalia-mode))

;; Add extensions
(use-package cape
  :demand t
  ;; Bind prefix keymap providing all Cape commands under a mnemonic key.
  ;; Press C-c p ? to for help.
  :bind ("C-c p" . cape-prefix-map) ;; Alternative key: M-<tab>, M-p, M-+
  ;; Alternatively bind Cape commands individually.
  ;; :bind (("C-c p d" . cape-dabbrev)
  ;;        ("C-c p h" . cape-history)
  ;;        ("C-c p f" . cape-file)
  ;;        ...)
  :init
  ;; Add to the global default value of `completion-at-point-functions' which is
  ;; used by `completion-at-point'.  The order of the functions matters, the
  ;; first function returning a result wins.  Note that the list of buffer-local
  ;; completion functions takes precedence over the global list.
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block)
  ;; (add-hook 'completion-at-point-functions #'cape-history)
  ;; ...
  )

;; (use-package nerd-icons
;;   :demand t
;;   )
;; (use-package nerd-icons-dired
;;   :demand t
;;   :hook
;;   (dired-mode . nerd-icons-dired-mode))

;; (setq dired-listing-switches "-lAhs --group-directories-first --sort=name --indicator-style=slash")
;; (setq dired-listing-switches "-lhsAvF --time-style=+%Y%m%dT%H%M%S --group-directories-first --indicator-style=slash")
(setq dired-listing-switches "-lhsAvF --group-directories-first")
(setq dired-mouse-drag-files t)
(setq mouse-drag-and-drop-region-cross-program t)
(setq mouse-1-click-follows-link nil)
(setq delete-by-moving-to-trash t)
(setq dired-dwim-target t  ; suggest a target for moving/copying intelligently
      ;; don't prompt to revert, just do it
      ;; dired-auto-revert-buffer #'dired-buffer-stale-p
      ;; Always copy/delete recursively
      dired-recursive-copies  'always
      dired-recursive-deletes 'top
      ;; Ask whether destination dirs should get created when copying/removing files.
      dired-create-destination-dirs 'ask
      image-dired-thumb-size 150
      dired-clean-up-buffers-too nil
      dired-clean-confirm-killing-deleted-buffers nil)
(global-auto-revert-mode 1)
(add-hook 'dired-mode-hook #'dired-hide-details-mode)

(defun lynn/delete-first-dired-line ()
  (let ((inhibit-read-only t))
    (save-excursion
      (goto-char (point-min))
      (delete-region (point) (line-end-position))
      (delete-char 1))))

;; (add-hook 'dired-after-readin-hook 'lynn/delete-first-dired-line)

(with-eval-after-load 'dired
  (require 'dired-x)
  (require 'dired-aux)
  (use-package dired-filter
    :config
    (setq dired-filter-revert 'always)
    )
  (use-package dired-narrow)

  ;; (use-package dired+
  ;;   :vc (:url "https://github.com/emacsmirror/dired-plus" :rev :newest)
  ;;   :demand t
  ;;   )

  ;; Set dired-x global variables here.  For example:
  (setq dired-x-hands-off-my-keys nil)
  (setq dired-omit-files "^\\.\\|~$")

  ;; Set dired-aux global variables here.  For example:
  (setq dired-create-destination-dirs 'ask
        dired-vc-rename-file t)

  ;; Set dired-plus global variables here.  For example:
  ;; (diredp-global-breadcrumbs-in-header-line-mode 1)
  )

;; Archive support for `dired-do-compress' and `dired-do-compress-to'.
;; New entries are prepended so more specific suffixes (e.g. .tar.7z)
;; are matched before less specific ones (e.g. .7z).
(with-eval-after-load 'dired-aux
  ;; Archives created by `dired-do-compress-to', and by `dired-do-compress'
  ;; on a directory.
  (setq dired-compress-files-alist
        (append
         '(("\\.tar\\.7z\\'" . "tar -cf - %i | 7z a -t7z -si %o")
           ("\\.7z\\'" . "7z a -t7z %o %i")
           ("\\.rar\\'" . "rar a %o %i"))
         dired-compress-files-alist))
  
  ;; default ones
  ;; '(("\\.tar\\.gz\\'" . "tar -cf - %i | gzip -c9 > %o")
  ;;   ("\\.tar\\.bz2\\'" . "tar -cf - %i | bzip2 -c9 > %o")
  ;;   ("\\.tar\\.xz\\'" . "tar -cf - %i | xz -c9 > %o")
  ;;   ("\\.tar\\.zst\\'" . "tar -cf - %i | zstd -19 -o %o")
  ;;   ("\\.tar\\.lz\\'" . "tar -cf - %i | lzip -c9 > %o")
  ;;   ("\\.tar\\.lzo\\'" . "tar -cf - %i | lzop -c9 > %o")
  ;;   ("\\.zip\\'" . "zip %o -r --filesync %i")
  ;;   ("\\.pax\\'" . "pax -wf %o %i"))


  ;; Decompression rules used by `dired-do-compress'.
  (setq dired-compress-file-suffixes
        (append
         '(("\\.tar\\.7z\\'" "" "7z x -so %i | tar -xf -")
           ("\\.tar\\.bz2\\'" "" "bzip2 -dc %i | tar -xf -")
           ("\\.rar\\'" "" "unrar x -o+ %i %o")
           ("\\.cbz\\'" "" "unzip -o -d %o %i")
           ("\\.cb7\\'" "" "7z x -aoa -o%o %i"))
         dired-compress-file-suffixes))

  ;; Single-file compression rules.  These apply when
  ;; `dired-compress-file-default-suffix' selects the given suffix.
  (setq dired-compress-file-alist
        (append
         '(("\\.zip\\'" . "zip %o %i")
           ("\\.7z\\'" . "7z a -t7z %o %i")
           ("\\.rar\\'" . "rar a %o %i"))
         dired-compress-file-alist)))

(add-hook 'dired-mode-hook
          (lambda ()
            ;; Set dired-x buffer-local variables here.  For example:
            (dired-omit-mode 1)
            ))

;;; diredfl.el --- Extra font lock rules for a more colourful dired  -*- lexical-binding: t; -*-

;; Copyright (C) 2017  Steve Purcell

;; Author: Steve Purcell <steve@sanityinc.com>
;; Author: Drew Adams
;; Keywords: faces
;; URL: https://github.com/purcell/diredfl
;; Package-Requires: ((emacs "24"))
;; Package-Version: 0.5

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; This is adapted from the extra font lock rules provided by Drew
;; Adams' `dired+' package, but published via a modern means, and with
;; support for older Emacsen removed.

;; Enable in all Dired buffers by calling or customising `diredfl-global-mode'.

;; Alternatively:

;;     (add-hook 'dired-mode-hook 'diredfl-mode)

;;; Code:

(require 'dired)

(defgroup diredfl ()
  "Extra font lock rules for a more colourful Dired."
  :group 'dired)

;; custom extension separated by file type

(defcustom diredfl-compressed-extensions '(".tar" ".taz" ".tgz" ".arj" ".lzh"
                                           ".lzma" ".xz" ".zip" ".z" ".Z" ".gz" ".bz2")
  "*List of compressed-file extensions, for highlighting."
  :type '(repeat string) :group 'diredfl)

(defcustom diredfl-audio-extensions '(".mp3" ".aac" ".opus" ".ogg" ".flac"
                                      ".wav" ".m4a" ".m4b" ".wav"
                                      ".mp4" ".mov" ".mkv" ".webm")
  "*List of audio-file extensions, for highlighting."
  :type '(repeat string) :group 'diredfl)

(defface diredfl-autofile-name
  '((((background dark)) (:background "#111313F03181")) ; Very dark blue
    (t                   (:background "#EEECEC0FCE7E"))) ; Very pale goldenrod
  "*Face used in Dired for names of files that are autofile bookmarks."
  :group 'diredfl)
(defvar diredfl-autofile-name 'diredfl-autofile-name)

(defface diredfl-compressed-file-name
  '((((background dark)) (:foreground "Blue"))
    (t                   (:foreground "Brown")))
  "*Face used for compressed file names."
  :group 'diredfl)
(defvar diredfl-compressed-file-name 'diredfl-compressed-file-name)

(defface diredfl-compressed-file-suffix
  '((((background dark)) (:foreground "Blue"))
    (t                   (:foreground "Yellow")))
  "*Face used for compressed file suffixes in Dired buffers.
This means the `.' plus the file extension.  Example: `.zip'."
  :group 'diredfl)
(defvar diredfl-compressed-file-suffix 'diredfl-compressed-file-suffix)

(defface diredfl-date-time '((t :inherit font-lock-variable-name-face))
                                        ; '((((background dark)) (:foreground "#74749A9AF7F7")) ; ~ med blue
                                        ;   (t                   (:foreground font-lock-variable-name-face)))
  "*Face used for date and time in Dired buffers."
  :group 'diredfl)
(defvar diredfl-date-time 'diredfl-date-time)

(defface diredfl-deletion
  '((t (:foreground "Yellow" :background "Red")))
  "*Face used for deletion flags (D) in Dired buffers."
  :group 'diredfl)
(defvar diredfl-deletion 'diredfl-deletion)

(defface diredfl-deletion-file-name
  '((t (:foreground "Red")))
  "*Face used for names of deleted files in Dired buffers."
  :group 'diredfl)
(defvar diredfl-deletion-file-name 'diredfl-deletion-file-name)

(defface diredfl-dir-heading
  '((((background dark)) (:foreground "Yellow" :background "#00003F3F3434")) ; ~ dark green
    (t                   (:foreground "Blue" :background "Pink")))
  "*Face used for directory headings in Dired buffers."
  :group 'diredfl)
(defvar diredfl-dir-heading 'diredfl-dir-heading)

(defface diredfl-dir-name
  '((((background dark))
     (:foreground "#7474FFFFFFFF" :background "#2C2C2C2C2C2C")) ; ~ cyan, dark gray
    (t (:foreground "DarkRed" :background "LightGray")))
  "*Face used for directory names."
  :group 'diredfl)
(defvar diredfl-dir-name 'diredfl-dir-name)

(defface diredfl-dir-priv
  '((((background dark))
     (:foreground "#7474FFFFFFFF" :background "#2C2C2C2C2C2C")) ; ~ cyan, dark gray
    (t (:foreground "DarkRed" :background "LightGray")))
  "*Face used for directory privilege indicator (d) in Dired buffers."
  :group 'diredfl)
(defvar diredfl-dir-priv 'diredfl-dir-priv)

(defface diredfl-exec-priv
  '((((background dark)) (:background "#4F4F3B3B2121")) ; ~ dark brown
    (t                   (:background "LightSteelBlue")))
  "*Face used for execute privilege indicator (x) in Dired buffers."
  :group 'diredfl)
(defvar diredfl-exec-priv 'diredfl-exec-priv)

;; For this to show up, you need `F' among the options in `dired-listing-switches'.
;; For example, I use "-alF" for `dired-listing-switches'.
(defface diredfl-executable-tag
  '((t (:foreground "#ff8700" :weight bold))) ; LS_COLORS EXEC=38;5;208;1
  "*Face used for executable file names and the `*' tag in Dired buffers."
  :group 'diredfl)
(defvar diredfl-executable-tag 'diredfl-executable-tag)

(defface diredfl-file-name
  '((((background dark)) (:foreground "Yellow"))
    (t                   (:foreground "Blue")))
  "*Face used for file names (without suffixes) in Dired buffers.
This means the base name.  It does not include the `.'."
  :group 'diredfl)
(defvar diredfl-file-name 'diredfl-file-name)

(defface diredfl-file-suffix
  '((((background dark)) (:foreground "#7474FFFF7474")) ; ~ light green
    (t                   (:foreground "DarkMagenta")))
  "*Face used for file suffixes in Dired buffers.
This means the `.' plus the file extension.  Example: `.elc'."
  :group 'diredfl)
(defvar diredfl-file-suffix 'diredfl-file-suffix)

(defface diredfl-flag-mark
  '((((background dark)) (:foreground "Blue" :background "#7575D4D41D1D")) ; ~ olive green
    (t                   (:foreground "Yellow" :background "Blueviolet")))
  "*Face used for flags and marks (except D) in Dired buffers."
  :group 'diredfl)
(defvar diredfl-flag-mark 'diredfl-flag-mark)

(defface diredfl-flag-mark-line
  '((((background dark)) (:background "#787831311414")) ; ~ dark red brown
    (t                   (:background "Skyblue")))
  "*Face used for flagged and marked lines in Dired buffers."
  :group 'diredfl)
(defvar diredfl-flag-mark-line 'diredfl-flag-mark-line)

(defface diredfl-ignored-file-name
  '(;; (((background dark)) (:foreground "#FFFF921F921F")) ; ~ salmon
    ;; (((background dark)) (:foreground "#A71F5F645F64")) ; ~ dark salmon
    (((background dark)) (:foreground "#C29D6F156F15")) ; ~ salmon
    (t                   (:foreground "#00006DE06DE0")))                  ; ~ dark cyan
  "*Face used for ignored file names  in Dired buffers."
  :group 'diredfl)
(defvar diredfl-ignored-file-name 'diredfl-ignored-file-name)

(defface diredfl-link-priv
  '((((background dark)) (:foreground "#00007373FFFF")) ; ~ blue
    (t                   (:foreground "DarkOrange")))
  "*Face used for link privilege indicator (l) in Dired buffers."
  :group 'diredfl)
(defvar diredfl-link-priv 'diredfl-link-priv)

(defface diredfl-no-priv
  '((((background dark)) (:background "#2C2C2C2C2C2C")) ; ~ dark gray
    (t                   (:background "LightGray")))
  "*Face used for no privilege indicator (-) in Dired buffers."
  :group 'diredfl)
(defvar diredfl-no-priv 'diredfl-no-priv)

(defface diredfl-number
  '((((background dark)) (:foreground "#FFFFFFFF7474")) ; ~ light yellow
    (t                   (:foreground "DarkBlue")))
  "*Face used for numerical fields in Dired buffers.
In particular, inode number, number of hard links, and file size."
  :group 'diredfl)
(defvar diredfl-number 'diredfl-number)

(defface diredfl-other-priv
  '((((background dark)) (:background "#111117175555")) ; ~ dark blue
    (t                   (:background "PaleGoldenrod")))
  "*Face used for l,s,S,t,T privilege indicators in Dired buffers."
  :group 'diredfl)
(defvar diredfl-other-priv 'diredfl-other-priv)

(defface diredfl-rare-priv
  '((((background dark)) (:foreground "Green" :background "#FFFF00008080")) ; ~ hot pink
    (t                   (:foreground "Magenta" :background "SpringGreen")))
  "*Face used for rare privilege indicators (b,c,s,m,p,S) in Dired buffers."
  :group 'diredfl)
(defvar diredfl-rare-priv 'diredfl-rare-priv)

(defface diredfl-read-priv
  '((((background dark)) (:background "#999932325555")) ; ~ burgundy / dark magenta
    (t                   (:background "MediumAquamarine")))
  "*Face used for read privilege indicator (w) in Dired buffers."
  :group 'diredfl)
(defvar diredfl-read-priv 'diredfl-read-priv)

(defface diredfl-symlink
  '((((background dark)) (:foreground "#00007373FFFF")) ; ~ blue
    (t                   (:foreground "DarkOrange")))
  "*Face used for symbolic links in Dired buffers."
  :group 'diredfl)
(defvar diredfl-symlink 'diredfl-symlink)

(defface diredfl-tagged-autofile-name
  '((((background dark)) (:background "#328C0411328C")) ; Very dark magenta
    (t                   (:background "#CD73FBEECD73"))) ; Very pale green
  "*Face used in Dired for names of files that are autofile bookmarks."
  :group 'diredfl)
(defvar diredfl-tagged-autofile-name 'diredfl-tagged-autofile-name)

(defface diredfl-write-priv
  '((((background dark)) (:background "#25258F8F2929")) ; ~ dark green
    (t                   (:background "Orchid")))
  "*Face used for write privilege indicator (w) in Dired buffers."
  :group 'diredfl)
(defvar diredfl-write-priv 'diredfl-write-priv)

;;; Define second level of fontifying.
(defconst diredfl-font-lock-keywords-1
  (list
   '("^  \\(.+:\\)$" 1 diredfl-dir-heading) ; Directory headers
   '("^  wildcard.*$" 0 'default) ; Override others, e.g. `l' for `diredfl-other-priv'.
   '("^  (No match).*$" 0 'default) ; Override others, e.g. `t' for `diredfl-other-priv'.
   '("[^ .]\\(\\.[^. /]+\\)$" 1 diredfl-file-suffix) ; Suffix, including `.'.
   '("\\([^ ]+\\) -> .+$" 1 diredfl-symlink)         ; Symbolic links

   ;; 1) Date/time and 2) filename w/o suffix.
   ;;    This is a bear, and it is fragile - Emacs can change `dired-move-to-filename-regexp'.
   `(,directory-listing-before-filename-regexp
     ;; (7 diredfl-date-time t t) ; Date/time, locale (western or eastern)
     ;; (2 diredfl-date-time t t) ; Date/time, ISO
     (7 font-lock-variable-name-face t t)
     (2 font-lock-variable-name-face t t)
     ;; (,(concat "\\(.+\\)\\(" (concat (funcall #'regexp-opt diredfl-compressed-extensions)
     ;;                                 "\\)[*]?$"))
     ;;  nil nil (0 diredfl-compressed-file-name keep t))
     ) ; Compressed-file suffix
   `(,directory-listing-before-filename-regexp
     ;; (7 diredfl-date-time t t) ; Date/time, locale (western or eastern)
     ;; (2 diredfl-date-time t t) ; Date/time, ISO
     (7 font-lock-variable-name-face t t)
     (2 font-lock-variable-name-face t t)
     ;; ("\\(.+\\)$" nil nil (0 diredfl-file-name keep t))
     ) ; Filename (not a compressed file)

   ;; Files to ignore are intentionally not font-locked here.  The
   ;; LS_COLORS extension rules added below handle archive and compressed
   ;; suffixes without marking their whole filenames as ignored.

   ;; ;; Audio-file (suffix)
   ;; (list (concat "\\(" (concat (funcall #'regexp-opt diredfl-audio-extensions) "\\)[*]?$"))
   ;;       1 'font-lock-regexp-grouping-construct t)

   ;; Compressed-file (suffix)
   ;; (list (concat "\\(" (concat (funcall #'regexp-opt diredfl-compressed-extensions) "\\)[*]?$"))
   ;;       1 diredfl-compressed-file-suffix t)
   ;; '("\\([*]\\)$" 1 diredfl-executable-tag t) ; Executable (*)
   ;; '("^\\(.+\\)\\*$" 1 diredfl-executable-tag t)
   ;; LS_COLORS EXEC style.  Match only the executable filename including
   ;; the `*' from `-F', leaving the listing prefix to diredfl's faces.
   '("^.* -[-rwxsStT]\\{2\\}[xst][-rwxsStT]\\{2\\}[xst][-rwxsStT]\\{2\\}[xst]"
     (".+" (dired-move-to-filename) nil (0 diredfl-executable-tag t)))
   ;; '("\\([*]\\)$" 1 diredfl-executable-tag t) ; Executable (*)
   ;; (list (concat "^" dired-re-maybe-mark dired-re-inode-size
   ;;               ".*\\([^ \n]+\\*\\)$")
   ;;       '(1 diredfl-executable-tag t)) ; Executable (*)

   ;; Inode, hard-links, & file size (. and , are for the decimal point, depending on locale)
   ;; See comment for `directory-listing-before-filename-regexp' in `files.el' or `files+.el'.
   ;; '("\\_<\\(\\([0-9]+\\([.,][0-9]+\\)?\\)[BkKMGTPEZY]?[ /]?\\)" 1 'diredfl-number)
   ;; (list (concat dired-re-maybe-mark dired-re-inode-size
   ;;               "\\([0-9]+\\([.,][0-9]+\\)?[BkKMGTPEZY]?\\)")
   ;;       '(1 diredfl-number))
   ;; (list (concat "\\_<\\([0-9]+\\([.,][0-9]+\\)?\\)[BkKMGTPEZY]?[ /]?")
   ;;       '(1 diredfl-number))

   ;; Directory names - exclude d:/..., Windows drive letter in a dir heading.
   ;; Highlight only the trailing "/" of a directory name, not the whole name.
   (list (concat dired-re-maybe-mark dired-re-inode-size "\\(d\\)[^:]")
         ;; '(1 diredfl-dir-priv t) '(".+" (dired-move-to-filename) nil (0 diredfl-dir-name t))
         '(1 diredfl-dir-priv t) '("\\(/\\)$" (dired-move-to-filename) nil (1 diredfl-dir-name t)))

   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]........\\(x\\)") ; o x
         '(1 diredfl-exec-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]........\\([lsStT]\\)") ; o misc
         '(1 diredfl-other-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps].......\\(w\\).") ; o w
         '(1 diredfl-write-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]......\\(r\\)..") ; o r
         '(1 diredfl-read-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps].....\\(x\\)...") ; g x
         '(1 diredfl-exec-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps].....\\([lsStT]\\)...") ; g misc
         '(1 diredfl-other-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]....\\(w\\)....") ; g w
         '(1 diredfl-write-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]...\\(r\\).....") ; g r
         '(1 diredfl-read-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]..\\(x\\)...") ; u x
         '(1 diredfl-exec-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]..\\([lsStT]\\)...") ; u misc
         '(1 diredfl-other-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps].\\(w\\)....") ; u w
         '(1 diredfl-write-priv))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]\\(r\\).....") ; u r
         '(1 diredfl-read-priv))

   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]........\\([-rwxlsStT]\\)") ; o -
         '(1 diredfl-no-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps].......\\([-rwxlsStT]\\).") ; g -
         '(1 diredfl-no-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]......\\([-rwxlsStT]\\)..") ; u -
         '(1 diredfl-no-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps].....\\([-rwxlsStT]\\)...") ; o -
         '(1 diredfl-no-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]....\\([-rwxlsStT]\\)....") ; g -
         '(1 diredfl-no-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]...\\([-rwxlsStT]\\).....") ; u -
         '(1 diredfl-no-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]..\\([-rwxlsStT]\\)......") ; o -
         '(1 diredfl-no-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps].\\([-rwxlsStT]\\).......") ; g -
         '(1 diredfl-no-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "[-bcdlps]\\([-rwxlsStT]\\)........") ; u -
         '(1 diredfl-no-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "\\(-\\)")
         '(1 diredfl-no-priv keep))

   (list (concat dired-re-maybe-mark dired-re-inode-size "\\([bcsmpS]\\)") ; (rare)
         '(1 diredfl-rare-priv keep))
   (list (concat dired-re-maybe-mark dired-re-inode-size "\\(l\\)[-rwxlsStT]") ; l
         '(1 diredfl-link-priv keep))

   (list (concat "^\\([^\n " (char-to-string dired-del-marker) "].*$\\)")
         '(1 diredfl-flag-mark-line prepend))                          ; Flag/mark lines
   (list (concat "^\\([^\n " (char-to-string dired-del-marker) "]\\)") ; Flags, marks (except D)
         '(1 diredfl-flag-mark prepend))

   (list (concat "^\\([" (char-to-string dired-del-marker) "].*$\\)") ; Deletion-flagged lines
         '(1 diredfl-deletion-file-name prepend))
   (list (concat "^\\([" (char-to-string dired-del-marker) "]\\)") ; Deletion flags (D)
         '(1 diredfl-deletion prepend)))
  "2nd level of Dired highlighting.  See `font-lock-maximum-decoration'.")


;;;###autoload
(define-minor-mode diredfl-mode
  "Enable additional font locking in `dired-mode'."
  :global nil
  (setq font-lock-defaults
        (if diredfl-mode
            '((dired-font-lock-keywords
               dired-font-lock-keywords
               diredfl-font-lock-keywords-1)
              t nil nil beginning-of-line)
          '(dired-font-lock-keywords t nil nil beginning-of-line)))
  (font-lock-refresh-defaults))

(defun diredfl--turn-on ()
  "Enable `diredfl-mode' in Dired buffers."
  (when (derived-mode-p 'dired-mode)
    (diredfl-mode)))

;;;###autoload
(define-globalized-minor-mode diredfl-global-mode diredfl-mode
  diredfl--turn-on
  :require 'diredfl)


(provide 'diredfl)
;;; diredfl.el ends here
;; ----

;; Built-in Dired also highlights the entire directory name (blue).  Restrict
;; that face to the trailing "/" so only the slash is coloured.
(with-eval-after-load 'dired
  (setq dired-font-lock-keywords
        (mapcar
         (lambda (keyword)
           (if (and (listp keyword)
                    (equal (nth 1 keyword)
                           '(".+" (dired-move-to-filename) nil (0 dired-directory-face))))
               (list (nth 0 keyword)
                     '("\\(/\\)$" (dired-move-to-filename) nil (1 dired-directory-face)))
             keyword))
         dired-font-lock-keywords)))

;;; LS_COLORS extension and filename highlighting for Dired

;; Extension and filename-specific patterns from
;; https://github.com/trapd00r/LS_COLORS.  Core type codes (di, ln, ex,
;; etc.) are deliberately omitted so diredfl and Denote keep control of
;; directories, symlinks, executables, and note structure.  Extension
;; entries colour only the suffix; filename-specific entries colour the
;; whole filename and take precedence over extension entries.  The LS
;; setup runs after Denote so extension faces override Denote's extension
;; face while Denote's date/title/keyword/etc. faces remain intact.

(defconst my-diredfl-ls-colors
  '(
    ("1"
     "*.bash_login" "*.bash_logout" "*.bash_profile" "*.entitlements"
     "*.epf" "*.hidden-color-scheme" "*.hidden-tmTheme" "*.ini" "*.last-run"
     "*.merged-ca-bundle" "*.pbxproj" "*.pcf" "*.plist" "*.profile" "*.psf"
     "*.rstheme" "*.strings" "*.sublime-build" "*.sublime-commands"
     "*.sublime-keymap" "*.sublime-project" "*.sublime-settings"
     "*.sublime-snippet" "*.sublime-workspace" "*.tmTheme"
     "*.user-ca-bundle" "*.viminfo" "*.xcconfig" "*.xcsettings"
     "*.xcuserstate" "*.xcworkspacedata" "*.zlogin" "*.zlogout" "*.zprofile"
     "*.zshenv" "*authorized_keys" "*cfg" "*conf" "*config" "*known_hosts"
     "*rc")
    ("38;5;074;1"
     "*.cjs" "*.js" "*.jsx" "*.mjs" "*.ts" "*.tsx")
    ("38;5;079;1"
     "*.coffee" "*.java" "*.jsm" "*.jsp")
    ("38;5;105;1"
     "*.css" "*.less" "*.sass" "*.scss")
    ("38;5;11"
     "*.Rproj")
    ("38;5;110"
     "*.H" "*.M" "*.S" "*.agdai" "*.h" "*.h++" "*.hi" "*.hpp" "*.hxx" "*.ii"
     "*.m" "*.mli" "*.s" "*.tcc")
    ("38;5;111"
     "*.doc" "*.docx" "*.odb" "*.odt" "*.pages" "*.rtf")
    ("38;5;111;4"
     "*.docm")
    ("38;5;112"
     "*.allow" "*.numbers" "*.ods" "*.xls" "*.xlsx")
    ("38;5;112;4"
     "*.xlsxm")
    ("38;5;114"
     "*.IFO" "*.MOV" "*.avi" "*.divx" "*.m2v" "*.m4v" "*.mkv" "*.mov"
     "*.mp4" "*.mpeg" "*.mpg" "*.ogm" "*.rmvb" "*.sample" "*.t" "*.wmv")
    ("38;5;115"
     "*.3g2" "*.3gp" "*.asf" "*.f4v" "*.flv" "*.gp3" "*.gp4" "*.ogv"
     "*.webm")
    ("38;5;115;1"
     "*.VOB" "*.vob")
    ("38;5;116"
     "*.application" "*.cue" "*.description" "*.directory" "*.m3u" "*.m3u8"
     "*.md5" "*.properties" "*.sfv" "*.theme" "*.torrent" "*.urlview"
     "*.webloc")
    ("38;5;117"
     "*.ass" "*.srt" "*.ssa" "*.sub" "*.sup" "*.vtt")
    ("38;5;121"
     "*.82p" "*.83p" "*.8eu" "*.8xe" "*.8xp")
    ("38;5;124"
     "*.bin" "*.fvd" "*.img" "*.iso" "*.nrg" "*.qcow" "*.sparseimage"
     "*.toast" "*.vcd" "*.vdi" "*.vfd" "*.vhd" "*.vhdx" "*.vmdk")
    ("38;5;125;1"
     "*.htm" "*.html" "*.jhtm" "*.mht")
    ("38;5;135;1"
     "*.astro" "*.ejs" "*.mustache" "*.pug" "*.svelte" "*.vue")
    ("38;5;136"
     "*.comp" "*.frag" "*.vert")
    ("38;5;136;1"
     "*.aiff" "*.alac" "*.ape" "*.cda" "*.flac" "*.mid" "*.midi" "*.pcm"
     "*.wav" "*.wv" "*.wvc")
    ("38;5;137;1"
     "*.3ga" "*.S3M" "*.aac" "*.amr" "*.au" "*.caf" "*.dat" "*.dts" "*.fcm"
     "*.m4a" "*.mod" "*.mp3" "*.mp4a" "*.oga" "*.ogg" "*.opus" "*.s3m"
     "*.sid" "*.wma")
    ("38;5;141"
     "*.PDF" "*.azw" "*.azw3" "*.cbr" "*.cbz" "*.chm" "*.djvu" "*.epub"
     "*.fb2" "*.mobi" "*.pdf")
    ("38;5;142"
     "*.libsonnet")
    ("38;5;155"
     "*.bazel" "*.bazelrc" "*.bazelversion" "*.bzl" "*.gradle" "*.nix"
     "*.rake" "*BUILD" "*Cargo.toml" "*Containerfile" "*Dockerfile"
     "*Makefile" "*WORKSPACE" "*dune")
    ("38;5;160"
     "*.PL")
    ("38;5;160;1"
     "*.err" "*.error" "*.stderr")
    ("38;5;166"
     "*.iml" "*.key" "*.odp" "*.pps" "*.ppt" "*.ppts" "*.pptx")
    ("38;5;166;4"
     "*.pptsm" "*.pptxm")
    ("38;5;168"
     "*.tf" "*.tfstate" "*.tfvars")
    ("38;5;172"
     "*.BAT" "*.awk" "*.bash" "*.bat" "*.fish" "*.kak" "*.nu" "*.sed" "*.sh"
     "*.vim" "*.zsh")
    ("38;5;178"
     "*.RData" "*.bib" "*.dhall" "*.dtd" "*.fxml" "*.hjson" "*.json"
     "*.json5" "*.jsonc" "*.jsonl" "*.jsonnet" "*.msg" "*.ndjson" "*.pgn"
     "*.rdata" "*.rego" "*.rnc" "*.rng" "*.rss" "*.sexp" "*.sgml" "*.toml"
     "*.xml" "*.xsd" "*.yaml" "*.yml")
    ("38;5;184"
     "*.adoc" "*.asciidoc" "*.etx" "*.info" "*.markdown" "*.md" "*.mdx"
     "*.mkd" "*.nfo" "*.norg" "*.org" "*.pod" "*.rst" "*.tex" "*.textile")
    ("38;5;190"
     "*.log")
    ("38;5;192;3"
     "*.asc" "*.bfe" "*.enc" "*.gpg" "*.p12" "*.p7s" "*.pem" "*.pgp" "*.sig"
     "*.signature" "*id_dsa" "*id_ecdsa" "*id_ed25519" "*id_rsa")
    ("38;5;196"
     "*.deny" "*.storyboard")
    ("38;5;197"
     "*.git" "*.github")
    ("38;5;203"
     "*.pm")
    ("38;5;208"
     "*.pl" "*.xib")
    ("38;5;213"
     "*.32x" "*.A64" "*.a00" "*.a52" "*.a64" "*.a78" "*.adf" "*.atr" "*.cdi"
     "*.fm2" "*.gb" "*.gba" "*.gbc" "*.gel" "*.gg" "*.ggl" "*.ipk" "*.j64"
     "*.nds" "*.nes" "*.rom" "*.sav" "*.sms" "*.st")
    ("38;5;215"
     "*.apk" "*.bsp" "*.cab" "*.crx" "*.deb" "*.dmg" "*.ear" "*.ipa" "*.jad"
     "*.jar" "*.pak" "*.pk3" "*.rpm" "*.vdf" "*.vpk" "*.war" "*.xpi")
    ("38;5;216"
     "*.dwg" "*.ply" "*.stl" "*.wrl")
    ("38;5;217"
     "*.spv")
    ("38;5;219"
     "*.scpt" "*.swift")
    ("38;5;220;1"
     "*AUTHORS" "*CHANGELOG" "*CHANGELOG.md" "*CHANGES" "*CODEOWNERS"
     "*CONTRIBUTING" "*CONTRIBUTING.md" "*CONTRIBUTORS" "*COPYING"
     "*COPYRIGHT" "*HISTORY" "*INSTALL" "*LICENSE" "*LICENSE.md" "*NOTICE"
     "*PATENTS" "*README" "*README.md" "*README.rst" "*VERSION")
    ("38;5;222"
     "*.msql" "*.mysql" "*.pgsql" "*.prisma" "*.prql" "*.sql")
    ("38;5;239"
     "*.CFUserTextEncoding" "*.DS_Store" "*.localized" "*.part"
     "*.r[0-9]{0,2}" "*.z[0-9]{0,2}" "*.zx[0-9]{0,2}" "*CodeResources"
     "*PkgInfo")
    ("38;5;240"
     "*.containerignore" "*.dockerignore" "*.gitattributes" "*.gitignore"
     "*.gitmodules" "*.opam" "*.pyc" "*Cargo.lock" "*MODULE.bazel.lock"
     "*pm_to_blib")
    ("38;5;241"
     "*.BUP" "*.aria2" "*.bak" "*.dll" "*.dump" "*.dylib" "*.elc" "*.eln"
     "*.mdump" "*.o" "*.orig" "*.rlib" "*.stackdump" "*.un~" "*.zcompdump"
     "*.zwc" "*core")
    ("38;5;242"
     "*.am" "*.hin" "*.in" "*.m4" "*.old" "*.out" "*.scan")
    ("38;5;243"
     "*MANIFEST" "*dune-project")
    ("38;5;244"
     "*.SKIP" "*.sassc" "*.swo" "*.swp" "*.tmp")
    ("38;5;248"
     "*.pid" "*.state" "*lock" "*lockfile")
    ("38;5;253"
     "*.txt")
    ("38;5;29"
     "*.cap" "*.dmp" "*.pcap")
    ("38;5;33"
     "*.pacnew")
    ("38;5;39"
     "*.lnk")
    ("38;5;40"
     "*.7z" "*.WARC" "*.a" "*.arj" "*.br" "*.bz2" "*.cpio" "*.gz" "*.lrz"
     "*.lz" "*.lzma" "*.lzo" "*.rar" "*.s7z" "*.sz" "*.tar" "*.tbz" "*.tgz"
     "*.warc" "*.xz" "*.z" "*.zip" "*.zipx" "*.zoo" "*.zpaq" "*.zst"
     "*.zstd" "*.zz")
    ("38;5;41"
     "*.ahk" "*.clj" "*.cljc" "*.cljs" "*.cljw" "*.gemspec" "*.ipynb" "*.py"
     "*.rb" "*.sc" "*.scala" "*.xsh")
    ("38;5;45"
     "*.automount" "*.device" "*.mount" "*.path" "*.service" "*.snapshot"
     "*.socket" "*.swap" "*.target" "*.timer" "*@.service")
    ("38;5;49"
     "*.R" "*.r")
    ("38;5;51"
     "*.dart")
    ("38;5;57"
     "*.car" "*.nib")
    ("38;5;60"
     "*.accdb" "*.accde" "*.accdr" "*.accdt" "*.db" "*.fmp12" "*.fp7"
     "*.localstorage" "*.mdb" "*.mde" "*.nc" "*.sqlite" "*.typelib")
    ("38;5;64;1"
     "*.tcl")
    ("38;5;66"
     "*.PFA" "*.afm" "*.fnt" "*.fon" "*.otf" "*.pfa" "*.pfb" "*.pfm" "*.ttf"
     "*.woff" "*.woff2")
    ("38;5;7"
     "*.1p" "*.3p" "*.cnc" "*.def" "*.ex" "*.example" "*.feature" "*.gbr"
     "*.ger" "*.ics" "*.map" "*.mf" "*.mfasl" "*.mi" "*.mm" "*.mtx" "*.pc"
     "*.pcb" "*.pi" "*.plt" "*.pot" "*.rdf" "*.ru" "*.sch" "*.scm" "*.sis"
     "*.spl" "*.sty" "*.sug" "*.tdy" "*.tfm" "*.tfnt" "*.tg" "*.vcard"
     "*.vcf" "*.xcf" "*.xln")
    ("38;5;73"
     "*.xltx")
    ("38;5;73;4"
     "*.xltm")
    ("38;5;76"
     "*.xla")
    ("38;5;78"
     "*.csv" "*.tsv")
    ("38;5;81"
     "*.C" "*.F" "*.F03" "*.F08" "*.F90" "*.F95" "*.agda" "*.asm" "*.c"
     "*.c++" "*.cc" "*.cl" "*.cp" "*.cpp" "*.cr" "*.cs" "*.ctp" "*.cxx"
     "*.el" "*.f" "*.f03" "*.f08" "*.f90" "*.f95" "*.for" "*.ftn" "*.go"
     "*.gs" "*.hs" "*.lagda" "*.lagda.md" "*.lagda.rst" "*.lagda.tex"
     "*.lhs" "*.lisp" "*.lua" "*.ml" "*.mll" "*.mly" "*.moon" "*.nim"
     "*.nimble" "*.php" "*.rkt" "*.rs" "*.sx" "*.twig" "*.v" "*.vala"
     "*.vapi" "*.vb" "*.vba" "*.vbs" "*.zig")
    ("38;5;90;1"
     "*.eml" "*.http")
    ("38;5;97"
     "*.JPG" "*.TIFF" "*.bmp" "*.cdr" "*.dicom" "*.flif" "*.gif" "*.icns"
     "*.ico" "*.jpeg" "*.jpg" "*.jxl" "*.nth" "*.png" "*.psd" "*.pxd"
     "*.pxm" "*.tif" "*.tiff" "*.webp" "*.wgsl" "*.xpm")
    ("38;5;99"
     "*.ai" "*.drw" "*.eps" "*.epsf" "*.ps" "*.svg")
    ("48;5;197;38;5;232"
     "*.diff")
    ("48;5;197;38;5;232;1"
     "*.patch")
    ("48;5;89;38;5;197;1;3;4;7"
     "*LS_COLORS")
    )
  "LS_COLORS extension and filename patterns, grouped by ANSI SGR style.")

(require 'cus-face)

(defconst my-diredfl-ls-colors--ansi-colors
  ["#000000" "#800000" "#008000" "#808000" "#000080" "#800080" "#008080" "#c0c0c0"
   "#808080" "#ff0000" "#00ff00" "#ffff00" "#0000ff" "#ff00ff" "#00ffff" "#ffffff"]
  "ANSI 16-color palette used by LS_COLORS SGR codes.")

(defun my-diredfl-ls-colors--xterm-color (n)
  "Return the #RRGGBB color for xterm 256-color index N."
  (cond
   ((and (integerp n) (>= n 0) (< n 16))
    (aref my-diredfl-ls-colors--ansi-colors n))
   ((and (>= n 16) (< n 232))
    (let* ((n (- n 16))
           (r (/ n 36))
           (g (/ (% n 36) 6))
           (b (% n 6))
           (levels [0 95 135 175 215 255]))
      (format "#%02x%02x%02x"
              (aref levels r) (aref levels g) (aref levels b))))
   ((and (>= n 232) (< n 256))
    (let ((v (+ 8 (* 10 (- n 232)))))
      (format "#%02x%02x%02x" v v v)))
   (t nil)))

(defun my-diredfl-ls-colors--parse-sgr (style)
  "Return face attributes for the ANSI SGR STYLE string."
  (let* ((codes (mapcar #'string-to-number (split-string style ";")))
         (attrs nil)
         (i 0)
         (len (length codes)))
    (while (< i len)
      (let ((code (nth i codes)))
        (cond
         ((= code 0) (setq attrs nil))
         ((= code 1) (setq attrs (plist-put attrs :weight 'bold)))
         ((= code 2) (setq attrs (plist-put attrs :weight 'light)))
         ((= code 3) (setq attrs (plist-put attrs :slant 'italic)))
         ((= code 4) (setq attrs (plist-put attrs :underline t)))
         ((= code 5) nil)
         ((= code 7) (setq attrs (plist-put attrs :inverse-video t)))
         ((= code 9) (setq attrs (plist-put attrs :strike-through t)))
         ((= code 21) (setq attrs (plist-put attrs :underline t)))
         ((= code 22) (setq attrs (plist-put attrs :weight 'normal)))
         ((= code 23) (setq attrs (plist-put attrs :slant 'normal)))
         ((= code 24) (setq attrs (plist-put attrs :underline nil)))
         ((= code 27) (setq attrs (plist-put attrs :inverse-video nil)))
         ((= code 29) (setq attrs (plist-put attrs :strike-through nil)))
         ((and (>= code 30) (<= code 37))
          (setq attrs (plist-put attrs :foreground
                                 (aref my-diredfl-ls-colors--ansi-colors (- code 30)))))
         ((= code 39) (setq attrs (plist-put attrs :foreground nil)))
         ((and (>= code 40) (<= code 47))
          (setq attrs (plist-put attrs :background
                                 (aref my-diredfl-ls-colors--ansi-colors (- code 40)))))
         ((= code 49) (setq attrs (plist-put attrs :background nil)))
         ((and (>= code 90) (<= code 97))
          (setq attrs (plist-put attrs :foreground
                                 (aref my-diredfl-ls-colors--ansi-colors (- code 82)))))
         ((and (>= code 100) (<= code 107))
          (setq attrs (plist-put attrs :background
                                 (aref my-diredfl-ls-colors--ansi-colors (- code 92)))))
         ((= code 38)
          (cond
           ((and (< (+ i 2) len) (= (nth (1+ i) codes) 5))
            (let ((color (my-diredfl-ls-colors--xterm-color (nth (+ i 2) codes))))
              (when color
                (setq attrs (plist-put attrs :foreground color)))
              (setq i (+ i 2))))
           ((and (< (+ i 4) len) (= (nth (1+ i) codes) 2))
            (setq attrs (plist-put attrs :foreground
                                   (format "#%02x%02x%02x"
                                           (nth (+ i 2) codes)
                                           (nth (+ i 3) codes)
                                           (nth (+ i 4) codes))))
            (setq i (+ i 4)))))
         ((= code 48)
          (cond
           ((and (< (+ i 2) len) (= (nth (1+ i) codes) 5))
            (let ((color (my-diredfl-ls-colors--xterm-color (nth (+ i 2) codes))))
              (when color
                (setq attrs (plist-put attrs :background color)))
              (setq i (+ i 2))))
           ((and (< (+ i 4) len) (= (nth (1+ i) codes) 2))
            (setq attrs (plist-put attrs :background
                                   (format "#%02x%02x%02x"
                                           (nth (+ i 2) codes)
                                           (nth (+ i 3) codes)
                                           (nth (+ i 4) codes))))
            (setq i (+ i 4)))))
         (t nil)))
      (setq i (1+ i)))
    attrs))

;; Themes such as `base16-stylix' override `diredfl-executable-tag' with
;; their own color.  Keep the LS_COLORS EXEC style authoritative for
;; executable filenames.
(face-spec-set 'diredfl-executable-tag
               (list (list t (my-diredfl-ls-colors--parse-sgr "38;5;208;1")))
               'face-override-spec)

(defun my-diredfl-ls-colors--face-name (style)
  "Return the face symbol for LS_COLORS SGR STYLE."
  (intern (concat "my-diredfl-ls-colors-"
                  (replace-regexp-in-string "[^[:alnum:]]+" "-" style))))

(defun my-diredfl-ls-colors--define-face (style)
  "Define and return the face for LS_COLORS SGR STYLE."
  (let ((face (my-diredfl-ls-colors--face-name style)))
    (custom-declare-face
     face
     (list (list t (my-diredfl-ls-colors--parse-sgr style)))
     (format "LS_COLORS face for ANSI SGR style %s." style)
     :group 'diredfl)
    face))

(defvar my-diredfl-ls-colors--extension-table nil)
(defvar my-diredfl-ls-colors--filename-alist nil)
(defvar my-diredfl-ls-colors--extension-regexps nil)
(defvar-local my-diredfl-ls-colors--current-face nil)

(defun my-diredfl-ls-colors--extension-regexp (ext)
  "Return an Emacs regexp matching the LS_COLORS extension EXT at end of name."
  (cond
   ((string= ext ".r[0-9]{0,2}") "\\.r[0-9]\\{0,2\\}\\'")
   ((string= ext ".z[0-9]{0,2}") "\\.z[0-9]\\{0,2\\}\\'")
   ((string= ext ".zx[0-9]{0,2}") "\\.zx[0-9]\\{0,2\\}\\'")
   (t (concat (regexp-quote ext) "\\'"))))

(defun my-diredfl-ls-colors--build ()
  "Build faces and lookup tables from `my-diredfl-ls-colors'."
  (setq my-diredfl-ls-colors--extension-table (make-hash-table :test #'equal)
        my-diredfl-ls-colors--filename-alist nil
        my-diredfl-ls-colors--extension-regexps nil)
  (dolist (group my-diredfl-ls-colors)
    (let ((face (my-diredfl-ls-colors--define-face (car group))))
      (dolist (pattern (cdr group))
        (cond
         ((string-prefix-p "*." pattern)
          (let ((ext (substring pattern 1)))
            (if (string-match-p "[][{}?*]" ext)
                (push (cons (my-diredfl-ls-colors--extension-regexp ext) face)
                      my-diredfl-ls-colors--extension-regexps)
              (puthash ext face my-diredfl-ls-colors--extension-table))))
         ((string-prefix-p "*" pattern)
          (push (cons (substring pattern 1) face)
                my-diredfl-ls-colors--filename-alist))
         (t nil)))))
  (setq my-diredfl-ls-colors--filename-alist
        (sort my-diredfl-ls-colors--filename-alist
              (lambda (a b) (> (length (car a)) (length (car b)))))))

(defun my-diredfl-ls-colors--next-regular-file (limit)
  "Move to the next unmarked, non-executable regular-file line before LIMIT.
Return a cons of the filename's start and end positions, or nil.

The leading `ls' fields vary with `dired-listing-switches' (for
example, `-s' puts a size before the permissions), so locate the
permission field instead of assuming it starts at a fixed column."
  (let (result)
    (while (and (not result)
                (< (point) limit)
                (re-search-forward "^ " limit t))
      (let* ((line-beg (line-beginning-position))
             (line-end (line-end-position)))
        ;; Dired's first column is the mark column.  Only unmarked lines
        ;; start with a space.
        (when (eq (char-after line-beg) ?\s)
          (save-excursion
            (goto-char line-beg)
            (when (and (dired-move-to-filename nil line-end)
                       (get-text-property (point) 'dired-filename))
              (let* ((start (point))
                     (head (buffer-substring-no-properties line-beg start))
                     (name (buffer-substring-no-properties start line-end))
                     (perms (and (string-match
                                  "\\([-dlbcps]\\)\\([-rwxsStT]\\{9\\}\\)"
                                  head)
                                 (match-string 0 head)))
                     (executable
                      (and perms
                           (eq (aref perms 0) ?-)
                           (or (memq (aref perms 3) '(?x ?s ?t))
                               (memq (aref perms 6) '(?x ?s ?t))
                               (memq (aref perms 9) '(?x ?s ?t))))))
                (when (and perms
                           (eq (aref perms 0) ?-)
                           (not executable)
                           (not (string-empty-p name))
                           (not (string-suffix-p "*" name))
                           (not (string-match-p " -> " name)))
                  (setq result (cons start line-end)))))))))
    result))

(defun my-diredfl-ls-colors--extension-match (name)
  "Return (START END FACE) for the longest LS_COLORS extension in NAME."
  (let ((best nil)
        (pos 0)
        (len (length name)))
    (while (string-match "\\." name pos)
      (let* ((start (match-beginning 0))
             (suffix (substring name start))
             (face (gethash suffix my-diredfl-ls-colors--extension-table)))
        (when (and face (> (length suffix)
                           (if best (- (nth 1 best) (nth 0 best)) 0)))
          (setq best (list start len face)))
        (dolist (entry my-diredfl-ls-colors--extension-regexps)
          (when (and (> (length suffix)
                        (if best (- (nth 1 best) (nth 0 best)) 0))
                     (string-match (car entry) suffix)
                     (= (match-beginning 0) 0)
                     (= (match-end 0) (length suffix)))
            (setq best (list start len (cdr entry)))))
        (setq pos (1+ start))))
    best))

(defun my-diredfl-ls-colors--filename-match (name)
  "Return (START END FACE) for the longest LS_COLORS filename pattern in NAME.
Filename-specific LS_COLORS patterns colour the whole filename, so START
is always zero and END is the length of NAME."
  (let ((len (length name)))
    (catch 'match
      (dolist (entry my-diredfl-ls-colors--filename-alist)
        (let ((suffix (car entry)))
          (when (string-suffix-p suffix name)
            (throw 'match (list 0 len (cdr entry)))))))))

(defun my-diredfl-ls-colors--match-extension (limit)
  "Font-lock matcher for LS_COLORS extensions before LIMIT."
  (let (candidate found)
    (while (and (not found)
                (setq candidate (my-diredfl-ls-colors--next-regular-file limit)))
      (let* ((start (car candidate))
             (end (cdr candidate))
             (name (buffer-substring-no-properties start end))
             (match (my-diredfl-ls-colors--extension-match name)))
        (when match
          (setq my-diredfl-ls-colors--current-face (nth 2 match))
          (set-match-data (list (+ start (nth 0 match))
                                (+ start (nth 1 match))))
          (goto-char (+ start (nth 1 match)))
          (setq found t))))
    found))

(defun my-diredfl-ls-colors--match-filename (limit)
  "Font-lock matcher for LS_COLORS filename patterns before LIMIT."
  (let (candidate found)
    (while (and (not found)
                (setq candidate (my-diredfl-ls-colors--next-regular-file limit)))
      (let* ((start (car candidate))
             (end (cdr candidate))
             (name (buffer-substring-no-properties start end))
             (match (my-diredfl-ls-colors--filename-match name)))
        (when match
          (setq my-diredfl-ls-colors--current-face (nth 2 match))
          (set-match-data (list (+ start (nth 0 match))
                                (+ start (nth 1 match))))
          (goto-char (+ start (nth 1 match)))
          (setq found t))))
    found))

(defun my-diredfl-ls-colors--face-at-match ()
  "Return the face recorded by the last LS_COLORS matcher."
  my-diredfl-ls-colors--current-face)

(defconst my-diredfl-ls-colors--font-lock-keywords
  '((my-diredfl-ls-colors--match-extension
     (0 (my-diredfl-ls-colors--face-at-match) t))
    (my-diredfl-ls-colors--match-filename
     (0 (my-diredfl-ls-colors--face-at-match) t)))
  "Font-lock keywords for LS_COLORS extension and filename highlighting.")

(defun my-diredfl-ls-colors-setup ()
  "Install LS_COLORS extension and filename font-lock rules.
Add the keywords at the end so their suffix faces override Denote's
extension face without affecting Denote's other filename faces."
  (font-lock-remove-keywords nil my-diredfl-ls-colors--font-lock-keywords)
  (font-lock-add-keywords nil my-diredfl-ls-colors--font-lock-keywords 'append)
  (font-lock-flush))

(my-diredfl-ls-colors--build)

;; dired plus spec for using denote dired mode
;; ---
;; (add-hook 'dired-mode-hook
;;           (lambda ()
;;             (setq-local font-lock-defaults
;;                         '((dired-font-lock-keywords)))
;;             (font-lock-refresh-defaults)))

;; (add-hook 'dired-mode-hook #'denote-dired-mode t)
;; ---


;; (defface my-dired-document-face
;;   '((t :foreground "cyan"))
;;   "")

;; (defface my-dired-audio-face
;;   '((t :foreground "green"))
;;   "")

;; (with-eval-after-load 'dired
;;   (setq dired-font-lock-keywords
;;         (append
;;          dired-font-lock-keywords
;;          '(("\\.\\(jpg\\|jpeg\\|png\\|gif\\|webp\\|svg\\|bmp\\|tiff\\)\\>"
;;             0 'font-lock-regexp-grouping-backslash)
;;            ("\\.\\(mp4\\|mkv\\|webm\\|avi\\|mov\\|wmv\\|m4v\\)\\>"
;;             0 'font-lock-regexp-grouping-construct)
;;            ("\\.\\(pdf\\|doc\\|docx\\|odt\\|rtf\\|txt\\|epub\\|djvu\\)\\>"
;;             0 'my-dired-document-face)
;;            ("\\.\\(sh\\|desktop\\|vcf\\|py\\)\\>"
;;             0 'success)
;;            ("\\.\\(mp3\\|flac\\|opus\\|ogg\\|wav\\|m4a\\|aac\\)\\>"
;;             0 'my-dired-audio-face)))))

;; (with-eval-after-load 'dired
;;   (setq dired-font-lock-keywords
;;         (append
;;          dired-font-lock-keywords
;;          '(

;;            ;; ## is required.
;;            ;; Once ## exists, match each section up to the next delimiter.
;;            ("\\(##\\)\\([^@=\\n]*\\(?:[@=][^@=\\n]\\)*?\\)\\(@@\\|==\\|--\\|__\\)"
;;             (1 'font-lock-comment-face)
;;             (2 'error)
;;             (3 'font-lock-comment-face))

;;            ;; Remaining sections.
;;            ("\\(@@\\|==\\|--\\|__\\)\\([^\\n]*?\\)\\(?=@@\\|==\\|--\\|__\\|\\.\\)"
;;             (1 'font-lock-comment-face)
;;             (2 'error))

;;            ))))


;; (defun denote-faces-artists-matcher (limit)
;;   "Match artists in a filename, not looking beyond LIMIT."
;;   (let ((initial-match-data (match-data))
;;         (initial-point (point)))
;;     (if (or (re-search-forward "##\\(?1:[^/]*?\\)\\(@@\\|==\\|--\\|__\\|\\.\\)[^/]*$" limit t)
;;             (re-search-forward "##\\(?1:[^/]*\\)$" limit t))
;;         (progn
;;           (goto-char (match-end 1))
;;           (set-match-data (list (match-beginning 1) (match-end 1)))
;;           (point))
;;       (goto-char initial-point)
;;       (set-match-data initial-match-data)
;;       nil)))

;; (defface my-denote-artists-face
;;   '((t :foreground "red" :weight bold))
;;   "Face for artists in Denote filenames.")

;; (add-hook 'dired-mode-hook
;;           (lambda ()
;;             (font-lock-add-keywords
;;              nil
;;              '((denote-faces-artists-matcher
;;                 (0 'my-denote-artists-face nil t)))
;;              'append)
;;             (font-lock-flush)
;;             (font-lock-ensure))
;;           100)

;; (add-hook 'dired-mode-hook
;;           (lambda ()
;;             (font-lock-add-keywords
;;              nil
;;              '(("##"
;;                 0 'denote-faces-delimiter nil))
;;              'append)
;;             (font-lock-flush)
;;             (font-lock-ensure))
;;           100)


;; (use-package dired-quick-sort
;;   :demand t
;;   :config
;;   (dired-quick-sort-setup)
;;   )


;; (with-eval-after-load 'dired
;;   (use-package dired+
;;     :vc (:url "https://github.com/emacsmirror/dired-plus" :rev :newest)
;;     :demand t
;;     )
;;   )

(use-package dirvish
  :init
  (dirvish-override-dired-mode)
  :hook
  ;; ((dirvish-mode . display-line-numbers-mode -1))
  (dired-mode . (lambda () (whitespace-mode -1)))
  :config
  ;; (setq dirvish-default-layout '(0 0.6 0.4))
  (setq dirvish-default-layout nil)
  (setq dirvish-layout-recipes
	'((0 0   0)
          (0 0.6 0.4)))
  (setq dirvish-reuse-session 'open)
  (setq dirvish-hide-details '(dired dirvish dirvish-side)
        dirvish-hide-cursor '(dirvish dirvish-side))
  (setq dirvish-mode-line-height 20
        dirvish-header-line-height 20)
  (setq dirvish-use-header-line nil)
  (setq dirvish-use-mode-line 'global)
  (setq dirvish-preview-disabled-exts
        '("doc" "docx" "xls" "xlsx" "ppt" "pptx" "odt" "ods" "odp" "kbdx"))

  ;; Segments
  (setq dirvish-header-line-format
        '(:left (path) :right (free-space))
        dirvish-mode-line-format
        '(:left (sort file-time " " file-size symlink) :right (omit yank index)))

  (setq dirvish-attributes
        (append
         '(vc-state)
         ;; Other attributes are displayed in the order they appear in this list.
         '(git-msg file-time file-size)))
  :custom
  (add-hook 'dirvish-directory-view-mode-hook (lambda () (nlinum-mode 0)))
  (dirvish-quick-access-entries
   '(("h" "~/"                          "Home")
     ("d" "~/Downloads/"                "Downloads")
     ("D" "~/Documents/"                "Documents")
     ("m" "~/Music/"                    "Music")
     )
   ))

;; (dirvish-define-preview eza (file)
;;   "Use `eza' to generate directory preview."
;;   :require ("eza") ; tell Dirvish to check if we have the executable
;;   (when (file-directory-p file) ; we only interest in directories here
;;     `(shell . ("eza" "-al" "--no-quotes"
;;                "--git" "--git-repos-no-status" "--smart-group"
;;                "--show-symlinks" "--mounts"
;;                "--header" "--binary" "--sort=name"
;;                "--icons" "never", file))))

(dirvish-define-preview eza (file)
  "Use `eza' to generate directory preview."
  :require ("eza")
  (when (file-directory-p file)
    `(shell . ("eza" "-al" "--no-quotes"
	       "--sort=name" "--no-filesize" "--no-user" "--no-time"
	       "--no-permissions"
	       "--icons" "never", file))))
(push 'eza dirvish-preview-dispatchers)

;; dirvish keybinds
(with-eval-after-load 'dirvish
  (evil-define-key 'normal dirvish-mode-map
    (kbd "<left>") 'dired-up-directory
    (kbd "<right>") 'dired-find-file
    ;;     (kbd "<up>") nil
    ;;     (kbd "<down>") nil
    ;;     (kbd "<up>") 'dired-previous-line
    ;;     (kbd "<down>") 'dired-next-line
    ;;     (kbd "C-r") 'dired-do-redisplay

    ;; (kbd "?")   'dirvish-dispatch
    (kbd "q")   'dirvish-quit
    (kbd "b")   'dirvish-quick-access
    (kbd "p")   'dirvish-yank
    (kbd "z")   'dirvish-history-jump
    (kbd "gh")  'dirvish-subtree-up
    (kbd "gl")  'dirvish-subtree-toggle
    (kbd "h")   'dired-up-directory
    (kbd "l")   'dired-find-file
    (kbd "ss")  'dirvish-symlink
    (kbd "sS")  'dirvish-relative-symlink
    (kbd "sh")  'dirvish-hardlink
    (kbd "yl")  'dirvish-copy-file-true-path
    (kbd "yn")  'dirvish-copy-file-name
    (kbd "yp")  'dirvish-copy-file-path
    (kbd "yr")  'dirvish-copy-remote-path
    (kbd "yy")  'dired-do-copy
    (kbd "TAB") 'dirvish-subtree-toggle
    (kbd "h") nil
    (kbd "l") nil
    (kbd "C-l") 'dired-filter-pop
    (kbd "f") nil
    (kbd "f") 'dired-filter-by-regexp
    (kbd ".") nil
    (kbd ".") 'dired-omit-mode
    (kbd ",") nil
    (kbd ",") 'dirvish-quicksort
    (kbd "r") nil
    (kbd "r") 'dired-do-rename
    (kbd "R") 'wdired-change-to-wdired-mode
    (kbd "p") nil
    (kbd "P") nil
    (kbd "p") 'dirvish-yank
    (kbd "P") 'dirvish-move
    (kbd "SPC") nil
    (kbd "k") 'dired-do-kill-lines
    (kbd "<mouse-1>") 'dired-find-file
    (kbd "<mouse-2>") 'dired-mouse-find-file
    (kbd "^") nil
    (kbd "-") nil
    (kbd "c") 'dired-do-copy
    (kbd "C") 'dired-do-rename
    (kbd "z") 'dired-do-compress-to
    (kbd "Z") 'dired-do-compress
    (kbd "m") 'my-dired-toggle-mark
    (kbd "u") nil
    (kbd "u") 'dired-unmark-all-marks
    (kbd "U") nil
    (kbd "U") 'revert-buffer
    (kbd ";") nil
    (kbd "a") nil
    (kbd "gs") 'find-file
    (kbd ";c") 'consult-zoxide-dired
    (kbd ";C") 'consult-zoxide
    (kbd ";n") 'dired-get-total-size
    (kbd ";d") 'my-dired-dups ; '
    (kbd ";s") 'my-kdeconnect-send-dired-files
    (kbd ";p") 'dirvish-layout-switch
    (kbd "o") nil
    ))

;; :ng "f"   #'dirvish-file-info-menu
;; :ng "S"   #'dirvish-quicksort
;; :gm [left]  #'dired-up-directory
;; :gm [right] #'dired-find-file
;; :m  "[h"  #'dirvish-history-go-backward
;; :m  "]h"  #'dirvish-history-go-forward
;; :m  "[e"  #'dirvish-emerge-next-group
;; :m  "]e"  #'dirvish-emerge-previous-group

;; :ng "M-b" #'dirvish-history-go-backward
;; :ng "M-f" #'dirvish-history-go-forward
;; :ng "M-n" #'dirvish-narrow
;; :ng "M-m" #'dirvish-mark-menu
;; :ng "M-s" #'dirvish-setup-menu
;; :ng "M-e" #'dirvish-emerge-menu

(use-package dired-duplicates)

;; denote.el --note taking

;; Extra Dired font-lock rule for Denote-named directories only.
;; Denote's own matchers require a component to run to the end of the line,
;; so the trailing "/" that Dired adds to directory names prevents titles and
;; keywords from being fontified.  These matchers replicate Denote's faces
;; for directories while allowing that trailing slash.

(defun my-denote-faces-dired-directory-matcher (limit)
  "Find the file name of a Denote-named directory in a Dired line.
Do not look beyond LIMIT."
  (let ((initial-match-data (match-data))
        (initial-point (point))
        (found nil))
    (while (and (not found)
                (re-search-forward "^.+$" limit t))
      (let ((saved-point (point)))
        (if (and (dired-move-to-filename)
                 (let ((name (buffer-substring (point) (line-end-position))))
                   (and (string-suffix-p "/" name)
                        (denote-file-has-denoted-filename-p name))))
            (setq found t)
          (goto-char saved-point))))
    (if found
        (let ((beg (point)))
          (goto-char (line-end-position))
          (set-match-data (list beg (point)))
          (point))
      (goto-char initial-point)
      (set-match-data initial-match-data)
      nil)))

(defun my-denote-faces-dir-signature-matcher (limit)
  "Match the signature of a Denote-named directory, allowing a trailing slash."
  (let ((initial-match-data (match-data))
        (initial-point (point)))
    (if (or (re-search-forward "==\\(?1:[^/]*?\\)\\(@@\\|--\\|__\\|==\\|\\.\\)[^/]*/*$" limit t)
            (re-search-forward "==\\(?1:[^/]*\\)/*$" limit t))
        (progn
          (goto-char (match-end 1))
          (set-match-data (list (match-beginning 1) (match-end 1)))
          (point))
      (goto-char initial-point)
      (set-match-data initial-match-data)
      nil)))

(defun my-denote-faces-dir-identifier-matcher (limit)
  "Match an identifier in a Denote directory, allowing a trailing slash."
  (let ((initial-match-data (match-data))
        (initial-point (point)))
    (if (or (re-search-forward "@@\\(?1:[^/]*?\\)\\(@@\\|--\\|__\\|==\\|\\.\\)[^/]*/*$" limit t)
            (re-search-forward "@@\\(?1:[^/]*\\)/*$" limit t))
        (progn
          (goto-char (match-end 1))
          (set-match-data (list (match-beginning 1) (match-end 1)))
          (point))
      (goto-char initial-point)
      (set-match-data initial-match-data)
      nil)))

(defun my-denote-faces-dir-title-matcher (limit)
  "Match the title in a Denote-named directory, allowing a trailing slash."
  (let ((initial-match-data (match-data))
        (initial-point (point)))
    (if (or (re-search-forward "--\\(?1:[^/]*?\\)\\(@@\\|--\\|__\\|==\\|\\.\\)[^/]*/*$" limit t)
            (re-search-forward "--\\(?1:[^/]*\\)/*$" limit t))
        (progn
          (goto-char (match-end 1))
          (set-match-data (list (match-beginning 1) (match-end 1)))
          (point))
      (goto-char initial-point)
      (set-match-data initial-match-data)
      nil)))

(defun my-denote-faces-dir-keywords-matcher (limit)
  "Match the keywords in a Denote-named directory, allowing a trailing slash."
  (let ((initial-match-data (match-data))
        (initial-point (point)))
    (if (or (re-search-forward "__\\(?1:[^/]*?\\)\\(@@\\|--\\|__\\|==\\|\\.\\)[^/]*/*$" limit t)
            (re-search-forward "__\\(?1:[^/]*\\)/*$" limit t))
        (progn
          (goto-char (match-end 1))
          (set-match-data (list (match-beginning 1) (match-end 1)))
          (point))
      (goto-char initial-point)
      (set-match-data initial-match-data)
      nil)))

(defconst my-denote-faces-dired-directory-keywords
  `((my-denote-faces-dired-directory-matcher
     (goto-char (match-beginning 0))
     (goto-char (match-end 0))
     ("\\(?1:[0-9]\\{4\\}\\)\\(?2:[0-9]\\{2\\}\\)\\(?3:[0-9]\\{2\\}\\)\\(?7:T\\)\\(?4:[0-9]\\{2\\}\\)\\(?5:[0-9]\\{2\\}\\)\\(?6:[0-9]\\{2\\}\\)"
      (goto-char (match-beginning 0))
      (goto-char (match-end 0))
      (1 'denote-faces-year nil t)
      (2 'denote-faces-month nil t)
      (3 'denote-faces-day nil t)
      (4 'denote-faces-hour nil t)
      (5 'denote-faces-minute nil t)
      (6 'denote-faces-second nil t)
      (7 'denote-faces-delimiter nil t))
     (my-denote-faces-dir-identifier-matcher
      (goto-char (match-beginning 0))
      (goto-char (match-end 0))
      (0 'denote-faces-date nil t))
     (my-denote-faces-dir-title-matcher
      (goto-char (match-beginning 0))
      (goto-char (match-end 0))
      (0 'denote-faces-title nil t))
     (my-denote-faces-dir-keywords-matcher
      (goto-char (match-beginning 0))
      (goto-char (match-end 0))
      (0 'denote-faces-keywords nil t))
     (my-denote-faces-dir-signature-matcher
      (goto-char (match-beginning 0))
      (goto-char (match-end 0))
      (0 'denote-faces-signature nil t))
     ("\\(@@\\|--\\|__\\|==\\)"
      (goto-char (match-beginning 0))
      (goto-char (match-end 0))
      (0 'denote-faces-delimiter nil t))
     ("\\.[^/]*/*$"
      (goto-char (match-beginning 0))
      (goto-char (match-end 0))
      (0 'denote-faces-extension nil t))))
  "Font-lock keywords for Denote-named directories in Dired buffers.")

;; (defun my-dired-modes () "Allows simultanious usage of diredfl and denote Di̇red modes."
;;        (diredfl-mode)
;;        (denote-dired-mode)
;;        (font-lock-add-keywords nil my-denote-faces-dired-directory-keywords t)
;;        (font-lock-flush)
;;        )

(defun my-denote-faces-dired-directory-setup ()
  (font-lock-remove-keywords
   nil my-denote-faces-dired-directory-keywords)
  (font-lock-add-keywords
   nil my-denote-faces-dired-directory-keywords t)
  (font-lock-flush))

(defun my-dired-modes ()
  (diredfl-mode)
  (denote-dired-mode)
  (my-denote-faces-dired-directory-setup)
  ;; Run last so LS_COLORS suffix faces override Denote's extension face.
  (my-diredfl-ls-colors-setup))

(with-eval-after-load 'denote
  ;; Denote re-adds its keywords during wdired edits; keep the LS suffix
  ;; override after that.
  (advice-add 'denote-dired-add-font-lock :after
              #'my-diredfl-ls-colors-setup))

(with-eval-after-load 'wdired
  (advice-add 'wdired-finish-edit :after
              #'my-diredfl-ls-colors-setup)
  (advice-add 'wdired-abort-changes :after
              #'my-diredfl-ls-colors-setup)
  (advice-add 'wdired-finish-edit :after
              #'my-denote-faces-dired-directory-setup)
  (advice-add 'wdired-abort-changes :after
              #'my-denote-faces-dired-directory-setup))


(setq org-agenda-files '("~/Documents/Notes/"))
(setq org-latex-compiler "lualatex")
(setq org-preview-latex-default-process 'dvisvgm)

(use-package denote
  :demand t
  :hook
  ((text-mode . denote-fontify-links-mode)
   ;; (dired-mode . diredfl-mode)
   ;; (dired-mode . denote-dired-mode)
   (dired-mode . my-dired-modes)
   )

  :config
  (setq denote-directory (expand-file-name "~/Documents/Notes/"))
  (setq denote-save-buffers nil)
  (setq denote-known-keywords '("emacs" "unix" "philosophy" "history" "school" "fleeting"))
  (setq denote-infer-keywords t)
  (setq denote-sort-keywords t)
  (setq denote-prompts '(title keywords))
  (setq denote-excluded-directories-regexp nil)
  (setq denote-keywords-to-not-infer-regexp nil)
  (setq denote-rename-confirmations '(rewrite-front-matter modify-file-name))
  (setq denote-date-prompt-use-org-read-date t)
  (setq denote-file-type 'org)
  (denote-rename-buffer-mode 1)
  )

                                        ; (use-package denote-roam
                                        ;   :after (denote org-roam)
                                        ;   :demand t
                                        ;   :config
                                        ;   ;; default is nil to include denote-journal entries in org-roam database
                                        ;   (setq denote-roam-include-journal nil
                                        ;         denote-roam-directory "~/Documents/Notes/")
                                        ;   (denote-roam-mode t)
                                        ;   )
                                        ;
                                        ; (use-package org-roam
                                        ;   :ensure t
                                        ;   :demand t
                                        ;   :custom
                                        ;   (org-roam-directory (file-truename "~/Documents/Notes/"))
                                        ;   :bind (("C-c n l" . org-roam-buffer-toggle)
                                        ;          ("C-c n f" . org-roam-node-find)
                                        ;          ("C-c n g" . org-roam-graph)
                                        ;          ("C-c n i" . org-roam-node-insert)
                                        ;          ("C-c n c" . org-roam-capture)
                                        ;          ;; Dailies
                                        ;          ("C-c n j" . org-roam-dailies-capture-today))
                                        ;   :config
                                        ;   ;; If you're using a vertical completion framework, you might want a more informative completion interface
                                        ;   (setq org-roam-node-display-template (concat "${title:*} " (propertize "${tags:10}" 'face 'org-tag)))
                                        ;   (org-roam-db-autosync-mode)
                                        ;   ;; If using org-roam-protocol
                                        ;   (require 'org-roam-protocol))

;; denote keybinds
(evil-define-key 'normal 'global
  (kbd "<leader>nn") 'denote
  (kbd "<leader>nd") 'denote-dired
  (kbd "<leader>ng") 'denote-grep
  (kbd "<leader>nr") 'denote-rename-file
  (kbd "<leader>nR") 'denote-rename-file-using-front-matter
  (kbd "<leader>nl") 'denote-link
  (kbd "<leader>nL") 'denote-add-links
  (kbd "<leader>nb") 'denote-backlinks
  (kbd "<leader>nqc") 'denote-query-contents-link
  (kbd "<leader>nqf") 'denote-query-filenames-link
  )
;; denote dired keybinds
(evil-define-key 'normal dired-mode-map
  (kbd "<leader>di") 'denote-dired-link-marked-notes
  (kbd "<leader>dr") 'denote-dired-rename-files
  (kbd "<leader>dk") 'denote-dired-rename-marked-files-with-keywords
  (kbd "<leader>dR") 'denote-dired-rename-marked-files-using-front-matter)



(defun open-file-external (file)
  (interactive "f")
  (let* ((file (expand-file-name file))
         (ext (downcase (or (file-name-extension file) "")))
         (program
          (cl-loop for (extensions command) in '((("mpg" "mpeg" "mp3" "mp4"
                                                   "avi" "wmv" "wav" "mov" "flv"
                                                   "ogm" "ogg" "mkv" "webm")
                                                  "mpv")
                                                 (("xbm" "pbm" "pgm" "ppm"
                                                   "pnm" "png" "gif" "bmp"
                                                   "tif" "jpeg" "jpg" "webp"
                                                   "heic")
                                                  "qview")
                                                 (("doc" "docx" "xls" "xlsx"
                                                   "ppt" "odt" "ods" "odg"
                                                   "odp")
                                                  "libreoffice")
                                                 (("pdf" "ps" "dvi")
                                                  "sioyek"))
                   when (member ext extensions)
                   return command)))
    (let ((process-connection-type nil))
      (start-process
       "open-file-external"
       nil
       (or program "xdg-open")
       file))))


;;; openwith.el --- Open files with external programs  -*- lexical-binding: t; -*-

;; Copyright (C) 2007  Markus Triska
;; Copyright (C) 2024  Lou Woell <lou.woell@posteo.de>
;; Copyright (C) 2026  Mykhailo Mishchenko <mdmisch@firemail.cc>

;; Author: Markus Triska <markus.triska@gmx.at>
;; Keywords: files, processes
;; URL: https://git.repetitions.de/openwith
;; Package-Requires: ((emacs "25.1"))
;; Version: 20260110.2

;; This file is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation; either version 2, or (at your option)
;; any later version.

;; This file is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with GNU Emacs; see the file COPYING.  If not, write to
;; the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
;; Boston, MA 02110-1301, USA.

;;; Commentary:

;; This lets you associate external applications with files so that
;; you can open them via C-x C-f, with RET in Dired, etc.

;; Copy openwith.el to your load-path and add to your .emacs:

;;    (require 'openwith)
;;    (openwith-mode t)

;; To customize associations etc., use:

;;    M-x customize-group RET openwith RET

;;; Code:

(defgroup openwith nil
  "Associate external applications with file name patterns."
  :group 'files
  :group 'processes)

(defcustom openwith-associations
  '(("\\.pdf\\'" "acroread" (file))
    ("\\.mp3\\'" "xmms" (file))
    ("\\.\\(?:mpe?g\\|avi\\|wmv\\)\\'" "mplayer" ("-idx" file))
    ("\\.\\(?:jp?g\\|png\\)\\'" "display" (file)))
  "Associations of file patterns to external programs.

File pattern is a regular expression describing the files to associate
with a program. The program arguments are a list of strings and symbols
and are passed to the program on invocation, where symbols `file' and
`gvfs-file' are replaced by the file to be opened.

`file' is replaced by the file path as is. For `gvfs-file', remote paths
are converted to the format understood by GVFS-capable applications (in
particular, all those from the GNOME/MATE ecosystem)."
  :group 'openwith
  :type '(repeat (list (regexp :tag "Files")
                       (string :tag "Program")
                       (sexp :tag "Parameters"))))

(defcustom openwith-confirm-invocation nil
  "Ask for confirmation before invoking external programs."
  :group 'openwith
  :type 'boolean)

(defun openwith-make-extension-regexp (strings)
  "Make a regexp that matches a string that starts with a '.', has
any of the supplied STRINGS, and is at the end of the string."
  (concat "\\." (regexp-opt strings) "$"))

(defun openwith/make-assocs (alist)
  "Transforms an ALIST of file types and programms into a valid list
for `openwith-associations'.

The elements in ALIST should have exactly three elements:

1. A list of strings to be transformed into regexps with
`openwith-make-extension-regexp'.

2. The programm to associate the regexp with as a string.

3. A list of arguments for the programm. The position of the
filepath is indicated by the symbol `file'."

  (mapcar #'(lambda (x) (let ((strings (car x))
                              (programm (cdr x)))
			  (cons (openwith-make-extension-regexp strings)
				programm)))
          alist))

(defun openwith-open-unix (command arglist)
  "Run external command COMMAND, in such a way that it is disowned
from the parent Emacs process. If Emacs dies, the process spawned
here lives on. ARGLIST is a list of strings,each an argument to
COMMAND."
  (let ((shell-file-name "/bin/sh"))
    (start-process-shell-command
     "openwith-process" nil
     (concat
      "exec nohup " command " "
      (mapconcat 'shell-quote-argument arglist " ")
      " >/dev/null"))))

(defun openwith-open-windows (file)
  "Run external command COMMAND, in such a way that it is disowned
from the parent Emacs process. If Emacs dies, the process spawned
here lives on. ARGLIST is a list of strings,each an argument to
COMMAND."
  (w32-shell-execute "open" file))

(defun openwith-gvfs-file (uri)
  "Given a URI from locating a resource via tramp, convert it into a
URI that can be opened through GVFS.  If URI does not point to a remote
resource, return as-is.

NOTE: Currently only supports SSH/SSHX methods on tramp."
  ;; Adapted from `empv--tramp-to-sftp-uri`.
  (if (not (file-remote-p uri))
      uri
    (let ((method (file-remote-p uri 'method))
          (user (file-remote-p uri 'user))
          (host (file-remote-p uri 'host))
          (localname (file-remote-p uri 'localname)))
      (if (not (member method (list "ssh" "sshx")))
          (user-error "openwith: method %s is not supported for opening through GVFS." method))
      (format "ssh://%s/%s"
              (if user
                  (format "%s@%s" user host)
                host)
              localname))))

(defun openwith/find-file (filename &rest rest)
  "Open FILENAME in Programm according to `openwith-associations'.

This is intended to be used as advice to `find-file'."
  (ignore rest)
  (when-let* ((filepath (expand-file-name filename))
              (oa (assoc filepath openwith-associations 'string-match-p))
              (program (cadr oa))
              (params (mapcar (lambda (x)
                                (cond ((eq x 'file) filepath)
                                      ((eq x 'gvfs-file)
                                       (openwith-gvfs-file filepath))
                                      (t x)))
                              (nth 2 oa))))
    (when (or (not openwith-confirm-invocation)
              (y-or-n-p (format "Open %s in %s?" filename program)))
      (if (eq system-type 'windows-nt)
          (openwith-open-windows filepath)
        (openwith-open-unix program params))
      (when (featurep 'recentf) (recentf-add-file filepath))
      (message (format "Opened %s in external program"
                       (file-name-nondirectory filepath))))))


;;;###autoload
(define-minor-mode openwith-mode
  "Automatically open files with external programs."
  :lighter ""
  :global t
  (if openwith-mode
      (progn
        (advice-add 'find-file :before-until 'openwith/find-file)
        (advice-add 'org-open-file :before-until 'openwith/find-file))
    (progn
      (advice-remove 'find-file 'openwith/find-file)
      (advice-remove 'org-open-file 'openwith/find-file))))


(provide 'openwith)
;;; openwith.el ends here

;; openwith is defined above in this file, so it does not need
;; `use-package', straight.el, or a separate library load.
(setq openwith-associations
      (openwith/make-assocs
       '((("mpg" "mpeg" "mp3" "mp4"
           "avi" "wmv" "wav" "mov" "flv"
           "ogm" "ogg" "mkv" "opus"
	   "m4a")
          "mpv"
          (file))
         (("xbm" "pbm" "pgm" "ppm"
           "pnm" "png" "gif" "bmp"
           "tif" "jpeg" "jpg")
          "imv"
          (file))
         (("doc" "docx" "xls" "xlsx"
           "ppt" "odt" "ods" "odg"
           "odp")
          "libreoffice" (file))
         (("pdf" "ps" "ps.gz" "dvi")
          "zathura"
          (file))
	 (("epub" "mobi" "azw" "azw3")
          "readest"
          (file)))))

(openwith-mode t)





;; custom pickers and what not
;; --------------------------------------------------------------------------------------------------------

(defun emacspeak-dired-zoxide (q)
  "(Q)Query zoxide  and launch Dired.
Shell Utility zoxide --- implemented in Rust --- lets you jump to
directories that are used often.
This command does for Emacs, what zoxide does at the  shell."
  (interactive "sZoxide:")
  (if-let
      ((zoxide (executable-find "zoxide"))
       (target
        (with-temp-buffer
          (if (= 0 (call-process zoxide nil t nil "query" q))
              (string-trim (buffer-string))))))
      (funcall-interactively #'dired  target)
    (unless zoxide (error "Install zoxide"))
    (unless target (error "No Match"))))

(defun emacspeak-dirvish-zoxide (q)
  "(Q)Query zoxide  and launch dirvish.
Shell Utility zoxide --- implemented in Rust --- lets you jump to
directories that are used often.
This command does for Emacs, what zoxide does at the  shell."
  (interactive "sZoxide:")
  (if-let
      ((zoxide (executable-find "zoxide"))
       (target
        (with-temp-buffer
          (if (= 0 (call-process zoxide nil t nil "query" q))
              (string-trim (buffer-string))))))
      (funcall-interactively #'dirvish  target)
    (unless zoxide (error "Install zoxide"))
    (unless target (error "No Match"))))


(defun emacspeak-fzf-zoxide (q)
  "Query zoxide  and launch fzf.
      Shell Utility zoxide --- implemented in Rust --- lets you jump to
      directories that are used often.
      This command does for Emacs, what zoxide does at the  shell."
  (interactive "sZoxide:")
  (if-let
      ((zoxide (executable-find "zoxide"))
       (target
        (with-temp-buffer
          (if (= 0 (call-process zoxide nil t nil "query" q))
              (string-trim (buffer-string))))))
      ;; (funcall-interactively #'fzf-find-file  target)
      (let ((default-directory (file-name-as-directory target)))
        (call-interactively #'fzf-find-file))
    (unless zoxide (error "Install zoxide"))
    (unless target (error "No Match"))))

(defun emacspeak-consult-zoxide (q)
  "(Q)Query zoxide  and launch my-consult-fd.
Shell Utility zoxide --- implemented in Rust --- lets you jump to
directories that are used often.
This command does for Emacs, what zoxide does at the  shell."
  (interactive "sZoxide:")
  (if-let
      ((zoxide (executable-find "zoxide"))
       (target
        (with-temp-buffer
          (if (= 0 (call-process zoxide nil t nil "query" q))
              (string-trim (buffer-string))))))
      ;; (funcall-interactively #'consult-fd  target)
      (let ((default-directory (file-name-as-directory target)))
        (call-interactively #'my-consult-fd))
    (unless zoxide (error "Install zoxide"))
    (unless target (error "No Match"))))


(defun string-quoted-p (str)
  (or
   (and (string-prefix-p "\"" str) (string-suffix-p "\"" str))
   (and (string-prefix-p "'" str) (string-suffix-p "'" str))))

(defun consult-zoxide ()
  (interactive)
  (let ((target
         (consult--read
          (consult--process-collection
              (lambda (x) (append
                           '("zoxide" "query" "-l")
                           (if (string-quoted-p x) (list x)
                             (split-string x))))
            :min-input 0)
          :prompt "Zoxide "
          :require-match nil
          :lookup #'consult--lookup-member
          ;; :require-match t
          :category 'file
          :sort nil
          )))
    (if target
        (let ((default-directory (concat target "/")))
          (call-interactively 'my-consult-fd))
      (call-interactively 'my-consult-fd))))

(defun consult-zoxide-dired ()
  "Query zoxide and open the selected directory in Dired.
Like `consult-zoxide', but opens the chosen directory in Dired instead
of prompting for a file with `my-consult-fd'."
  (interactive)
  (let ((target
         (consult--read
          (consult--process-collection
              (lambda (x) (append
                           '("zoxide" "query" "-l")
                           (if (string-quoted-p x) (list x)
                             (split-string x))))
            :min-input 0)
          :prompt "Zoxide Dired "
          :require-match nil
          :lookup #'consult--lookup-member
          :category 'file
          :sort nil)))
    (dired (if target
               (file-name-as-directory target)
             default-directory))))

(defun my-consult-fd ()
  (interactive)
  (let ((files
         (process-lines "fd" "--type" "file")))
    (when files
      (let ((file
             (consult--read
              files
              :prompt "Find file: "
              :category 'file
              ;; :sort nil
              :require-match t)))
        (when file
          (find-file file))))))


(defun my/diff-auto-save-file ()
  "Get auto-save #file# difference with current buffer."
  (interactive)
  (diff (make-auto-save-file-name) (current-buffer) nil 'noasync))

(defun auto-save-file-remove ()
  "Delete auto-save #file# if exist."
  (interactive)
  (let ((filename (make-auto-save-file-name)))
    (if (not (file-exists-p filename))
        (message (concat "File " filename " don't exist"))
      ;; else
      (delete-file filename nil) ; no trash
      (message (concat "File " filename " succesfully removed."))
      )))

(setq make-backup-files nil)

(use-package diff-hl
  :ensure t
  :demand t
  :after magit
  :custom
  ;; If working via Tramp is slow, try setting the following:
  (diff-hl-disable-on-remote t)
  :hook
  ((magit-pre-refresh . diff-hl-magit-pre-refresh)
   (magit-post-refresh . diff-hl-magit-post-refresh)
   (vc-checkin . diff-hl-update))
  :config
  (global-diff-hl-mode 1))

(use-package flycheck
  :ensure t
  :hook ((after-init . global-flycheck-mode)
         ;; Show diagnostics inline, next to the code (Error Lens style)
         (after-init . global-flycheck-annotate-mode))
  :config
  ;; Report Eglot's LSP diagnostics through Flycheck
  (global-flycheck-eglot-mode 1))



(add-hook 'prog-mode-hook
          (lambda ()
            (add-hook 'before-save-hook 'eglot-format nil t)))

(add-hook 'nix-mode-hook 'eglot-ensure)
(add-hook 'nix-ts-mode-hook 'eglot-ensure)
(add-hook 'typst-ts-mode-hook 'eglot-ensure)

(with-eval-after-load 'eglot
  (dolist (mode '((nix-mode . ("nixd"))))
    (add-to-list 'eglot-server-programs mode))

  (with-eval-after-load 'typst-ts-mode
    (add-to-list 'eglot-server-programs
                 `((typst-ts-mode) .
                   ,(eglot-alternatives `(,typst-ts-lsp-download-path
                                          "tinymist"
                                          "typst-lsp"))))))

(use-package markdown-mode
  :mode ("README\\.md\\'" . gfm-mode)
  :init
  (setq markdown-command "multimarkdown"
        markdown-gfm-additional-languages '("sh")
        markdown-make-gfm-checkboxes-buttons t
        markdown-fontify-whole-heading-line t
        markdown-fontify-code-blocks-natively t
        markdown-mouse-follow-link nil
        )
  :custom
  (add-to-list 'major-mode-remap-alist '(markdown-mode . gfm-mode)))

(use-package haskell-mode
  :mode ("\\.hs\\'")
  :init
  (setq haskell-process-suggest-remove-import-lines t  ; warnings for redundant imports etc
        haskell-process-auto-import-loaded-modules t))

(use-package typst-ts-mode
  :mode ("\\.typ\\'"))

;; Add to your init.el before loading nix-ts-mode
(setq treesit-font-lock-level 4)
(setopt treesit-enabled-modes t)
(use-package nix-ts-mode
  :mode ("\\.nix\\'"))

(use-package qml-ts-mode
  ;; :after eglot
  ;; :config
  ;; (add-to-list 'lsp-language-id-configuration '(qml-ts-mode . "qml-ts"))
  ;; (lsp-register-client
  ;;  (make-lsp-client :new-connection (lsp-stdio-connection '("qmlls", "-E"))
  ;;                   :activation-fn (lsp-activate-on "qml-ts")
  ;;                   :server-id 'qmlls))
  ;; (add-hook 'qml-ts-mode-hook (lambda ()
  ;;                               (setq-local electric-indent-chars '(?\n ?\( ?\) ?{ ?} ?\[ ?\] ?\; ?,))
  ;;                               (lsp-deferred)))
  )

(setq major-mode-remap-alist
      '((python-mode . python-ts-mode)
        (lua-mode . lua-ts-mode)
        (sh-mode . bash-ts-mode)
        (c-mode . c-ts-mode)
        (c++-mode . c++-ts-mode)
        (c-or-c++-mode . c-or-c++-ts-mode)
        (css-mode . css-ts-mode)
        (dockerfile-mode . dockerfile-ts-mode)
        (elixir-mode . elixir-ts-mode)
        (heex-mode . heex-ts-mode)
        (html-mode . html-ts-mode)
        (java-mode . java-ts-mode)
        (javascript-mode . js-ts-mode)
        (js-mode . js-ts-mode)
        (js-json-mode . json-ts-mode)
        ;; (js-json-mode . js-ts-mode)
        (typescript-mode . typescript-ts-mode)
        (tsx-mode . tsx-ts-mode)
        (php-mode . php-ts-mode)
        (ruby-mode . ruby-ts-mode)
        (conf-toml-mode . toml-ts-mode)
        (yaml-mode . yaml-ts-mode)
        )
      )


(use-package kdeconnect
  :demand t
  :config
  (setq kdeconnect-devices '(("Redmi Note 12 Pro + 5G" . "3ba0cca3bccf4a9fa485bfaaa0f55c97")))
  (setq kdeconnect-active-device '("Redmi Note 12 Pro + 5G" . "3ba0cca3bccf4a9fa485bfaaa0f55c97")))



(put 'dired-find-alternate-file 'disabled nil)

(use-package magit)
(use-package vi-tilde-fringe
  :config
  (global-vi-tilde-fringe-mode))
(use-package vterm
  :config
  (setq vterm-kill-buffer-on-exit t)
  (evil-define-key 'normal 'global (kbd "<leader>ot") 'my/vterm-popup)
  ;; (map! :map vterm-mode-map
  ;;       "C-q"   #'vterm-send-next-key
  ;;       :n "0"  #'+vterm/beginning-of-line
  ;;       :n "dd" #'+vterm/delete-line)

  ;; (setq-hook! 'vterm-mode-hook
  ;;             ;; Don't prompt about dying processes when killing vterm
  ;;             confirm-kill-processes nil
  ;;             ;; Prevent premature horizontal scrolling
  ;;             hscroll-margin 0)
  )

(defun my/vterm-popup ()
  "Open vterm in a bottom popup at 20% of the frame height."
  (interactive)
  (let ((display-buffer-alist
         '(("^\\*vterm\\*"
            (display-buffer-reuse-window display-buffer-at-bottom)
            (window-height . 0.2)
            (preserve-size . (nil . t))))))
    (vterm)))
