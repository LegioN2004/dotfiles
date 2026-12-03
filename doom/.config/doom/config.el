;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 14 :weight 'semi-light))
;;(setq doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)
;; Specify both a dark and light theme, like so and Doom will choose which one
;; to load based on your system light/dark setting:
;;
;;   (setq doom-theme '(doom-one   . doom-one-light))   ; (DARK . LIGHT)
;;
;; If you want more pro-active theme switching based on OS light/dark mode, look
;; up the `auto-dark' package.

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;; Exit insert mode with C-c (matching Neovim)
(map! :i "C-c" #'evil-normal-state)

;; Keep vim-style copy/cut/paste (y, d, c, x, p) inside Emacs instead of the system clipboard.
;; Use "+y / "+p (or Cmd+C / Cmd+V / Cmd+X) when you explicitly want the system clipboard.
(setq select-enable-clipboard nil)
(map! "s-c" #'clipboard-kill-ring-save
      "s-v" #'clipboard-yank
      "s-x" (cmds! (doom-region-active-p) #'clipboard-kill-region
                   #'execute-extended-command))

;; Remove all padding/margins around terminal and popup windows so terminal fills full space.
;; Keep window-resize-pixelwise nil (row-snapped) so vterm doesn't leave a fractional gap at bottom,
;; while frame-resize-pixelwise stays t for yabai tiling.
(setq +popup-margin-width nil
      window-resize-pixelwise nil)
(add-to-list 'default-frame-alist '(internal-border-width . 0))

(after! vterm
  (defun +vterm-zero-padding-h ()
    (when (derived-mode-p 'vterm-mode)
      ;; 0px left fringe, 1px right fringe so Emacs puts truncation glyph in the 1px fringe
      ;; instead of stealing a full character column on the right edge.
      (set-window-fringes nil 0 1)
      (set-window-margins nil 0 0)))
  (add-hook 'vterm-mode-hook #'+vterm-zero-padding-h)
  (add-hook '+popup-buffer-mode-hook #'+vterm-zero-padding-h 'append)
  (set-popup-rule! "^\\*\\(?:doom:\\)?vterm" :size 0.35 :vslot -5 :select t :modeline nil :quit nil :ttl nil))

;; Java LSP (`lsp-java` + Eclipse JDT.LS)
;; JDT.LS 1.57+ requires Java 21+ to launch the server, while system `java` is 17.
(after! lsp-mode
  ;; Avoid prompting on huge mono-repos or watching thousands of directories
  (setq lsp-auto-guess-root t
        lsp-enable-file-watchers nil)

  ;; For standalone Java files (outside Maven/Gradle/Eclipse projects), scope LSP
  ;; to the file's own directory instead of climbing to an outer mono-repo .git root.
  (defadvice! +java-lsp-scope-root-a (fn)
    :around #'lsp--suggest-project-root
    (if (derived-mode-p 'java-mode 'java-ts-mode)
        (or (cl-some (lambda (marker)
                       (locate-dominating-file default-directory marker))
                     '("pom.xml" "build.gradle" "build.gradle.kts"
                       "settings.gradle" "settings.gradle.kts" "gradlew" ".project"))
            default-directory)
      (funcall fn))))

;; Prevent transient LSP startup/cancellation errors from popping Corfu debug tracebacks
(after! cape
  (advice-add #'lsp-completion-at-point :around #'cape-wrap-silent))

(after! lsp-java
  (let ((java21 "/opt/homebrew/opt/openjdk@21/bin/java")
        (jdk17-home "/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home")
        (jdk21-home "/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"))
    (when (file-executable-p java21)
      (setq lsp-java-java-path java21))

    ;; Fix upstream lsp-java-9-args passing "--add-opens ..." as a single argv token
    (setq lsp-java-9-args
          '("--add-modules=ALL-SYSTEM"
            "--add-opens=java.base/java.util=ALL-UNNAMED"
            "--add-opens=java.base/java.lang=ALL-UNNAMED"))

    ;; Use macOS ARM config directory when running on Apple Silicon
    (when (and (eq system-type 'darwin)
               (string-match-p "arm64\\|aarch64" system-configuration))
      (let ((arm-cfg (expand-file-name "config_mac_arm" lsp-java-server-install-dir)))
        (when (file-directory-p arm-cfg)
          (setq lsp-java-server-config-dir arm-cfg))))

    ;; Register installed JDKs so Java 17 & Java 21 projects both resolve cleanly
    (let ((runtimes '()))
      (when (file-directory-p jdk17-home)
        (push `(:name "JavaSE-17" :path ,jdk17-home :default t) runtimes))
      (when (file-directory-p jdk21-home)
        (push `(:name "JavaSE-21" :path ,jdk21-home) runtimes))
      (when runtimes
        (setq lsp-java-configuration-runtimes (vconcat (nreverse runtimes)))))))
