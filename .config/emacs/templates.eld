;;; Tempel templates  -*- mode: lisp-data; -*-
;;
;; Format: a `mode' symbol, then its templates.
;; Syntax cheatsheet:
;;   p    -> field / point         r    -> the active region
;;   n    -> newline               n>   -> newline + indent
;;   r>   -> region, reindented    "…"  -> literal string

fundamental-mode

(user    (user-login-name))
(host    (system-name))
(name    (user-full-name))
(email   (progn user-mail-address))
(sig     (user-full-name) " <" (progn user-mail-address) ">")
(today   (format-time-string "%Y-%m-%d"))
(day     (format-time-string "%A"))
(month   (format-time-string "%B"))
(week    (format-time-string "W%V"))
(now     (format-time-string "%Y-%m-%d %H:%M"))
(time    (format-time-string "%H:%M"))
(time12  (format-time-string "%I:%M %p"))
(iso     (format-time-string "%Y-%m-%dT%H:%M:%S%z"))      ; ISO-8061
(utc     (format-time-string "%Y-%m-%dT%H:%M:%SZ" nil t)) ; ISO-8601 (normalized to UTC)
(utcnow  (format-time-string "%Y-%m-%d %H:%M UTC" nil t)) ; Human-friendly UTC
(rfc     (format-time-string "%a, %d %b %Y %H:%M:%S %z")) ; RFC 2822/5322 date format (email date headers, RSS feeds)
(epoch   (format-time-string "%s"))                       ; Unix/POSIX time
(stamp   (format-time-string "%Y%m%d-%H%M%S"))            ; Filename-safe timestamp
(file    (file-name-nondirectory (or (buffer-file-name) (buffer-name))))
(rule    (make-string 60 ?-))

prog-mode

(todo       (abi/comment-prefix) "TODO(abi): " r)
(fixme      (abi/comment-prefix) "FIXME(abi): " r)
(bug        (abi/comment-prefix) "BUG(abi): " r)
(hack       (abi/comment-prefix) "HACK(abi): " r)
(temp       (abi/comment-prefix) "TEMP(abi): " r)
(important  (abi/comment-prefix) "IMPORTANT(abi): " r)
(question   (abi/comment-prefix) "QUESTION(abi): " r)
(note       (abi/comment-prefix) "NOTE(abi): " r)
(perf       (abi/comment-prefix) "PERF(abi): " r)

emacs-lisp-mode

;; Structure
(defun     "(defun " (p "name") " (" p ")" n> "\"" (p "TODO.") "\"" n> r> ")")
(command   "(defun " (p "name") " ()" n> "\"" (p "TODO.") "\"" n> "(interactive)" n> r> ")")
(lambda    "(lambda (" p ")" n> r> ")")
(defvar    "(defvar " p " " p n> "\"" p "\")")
(defcustom "(defcustom " p " " p n> "\"" p "\"" n> ":type '" p n> ":group '" p ")")
(defmacro  "(defmacro " (p "name") " (" p ")" n> r> ")")
(autoload  ";;;###autoload")

;; Control flow
(let       "(let ((" p " " p "))" n> r> ")")
(whenlet   "(when-let* ((" p " " p "))" n> r> ")")
(dolist    "(dolist (" p " " p ")" n> r> ")")
(pcase     "(pcase " (p "expr") n> "(" p " " p ")" n> "(_ " p "))")

;; Configuration
(use       "(use-package " p n> r> ")")
(hook      "(add-hook '" p "-hook #'" p ")")
(advice    "(advice-add #'" p " " (p ":around") " #'" p ")")

org-mode

;; Blocks
(src     "#+begin_src " p n r n "#+end_src")
(quote   "#+begin_quote" n r n "#+end_quote")
(example "#+begin_example" n r n "#+end_example")
(comment "#+begin_comment" n r n "#+end_comment")

;; File properties
(header  "#+TITLE: " p n "#+AUTHOR: " (user-full-name) n)
(startup "#+STARTUP: " p)
(tangle  "#+PROPERTY: header-args:" (p "emacs-lisp") " :tangle " (p "yes"))

c++-mode c++-ts-mode

;; Structure
(ans    "namespace {" n r n "} // namespace")
(ns     "namespace " (p "name" name) " {" n r n "} // namespace " (s name))
(class  "class " (p "Name" name) " {" n "public:" n> (s name) "(" p ");" n> "~" (s name) "();" n "private:" n> r> n "};")
(struct "struct " p " {" n> r> n "};")
(enum   "enum class " p " {" n> r> n "};")
(template "template <typename " p ">" n>)
(main   "int main(int argc, char* argv[]) {" n> r> n> "return 0;" n "}")

;; Special members
(defcopy (p "Class" name) "(const " (s name) "&) = default;" n>
         (s name) "& operator=(const " (s name) "&) = default;")
(defmove (p "Class" name) "(" (s name) "&&) = default;" n>
         (s name) "& operator=(" (s name) "&&) = default;")
(nocopy (p "Class" name) "(const " (s name) "&) = delete;" n>
        (s name) "& operator=(const " (s name) "&) = delete;")
(nomove (p "Class" name) "(" (s name) "&&) = delete;" n>
        (s name) "& operator=(" (s name) "&&) = delete;")
(vdtor  "virtual ~" p "() = default;")

;; Control flow
(fori   "for (std::size_t " (p "i" i) " = 0; " (s i) " < " p "; ++" (s i) ") {" n> r> n "}" >)
(forv   "for (auto " p " : " p ") {" n> r> n "}" >)
(forr   "for (const auto& " p " : " p ") {" n> r> n "}" >)
(switch "switch (" p ") {" n> "case " p ":" n> r> n> "break;" n> "default:" n> "break;" n "}" >)
(lambda "[" p "](" p ") {" n> r> n "}" >)
(try    "try {" n> r> n "} catch (const " (p "std::exception") "& e) {" n> p n "}" >)

;; Misc
(print  "std::println(\"{}\", " p ");")
(sc     "static_cast<" p ">(" r ")")
(dc     "dynamic_cast<" p ">(" r ")")
(rc     "reinterpret_cast<" p ">(" r ")")
(cc     "const_cast<" p ">(" r ")")
(bc     "std::bit_cast<" p ">(" r ")")
(mv     "std::move(" r ")")
(sa     "static_assert(" p ", \"" p "\");")

python-base-mode

;; Structure
(def       "def " p "(" p ") -> " p ":" n> r>)
(class     "class " p ":" n> "def __init__(self, " p ") -> None:" n> r>)
(dataclass "@dataclass" n> "class " p ":" n> r>)
(enum      "class " p "(Enum):" n> r>)
(property  "@property" n> "def " p "(self) -> " p ":" n> r>)
(main      "def main() -> None:" n> r> n n n "if __name__ == \"__main__\":" n> "main()")

;; Special members
(classmethod  "@classmethod" n> "def " p "(cls, " p ") -> Self:" n> r>)
(staticmethod "@staticmethod" n> "def " p "(" p ") -> " p ":" n> r>)
(repr      "def __repr__(self) -> str:" n> "return f\"{type(self).__name__}(" p ")\"")
(context   "def __enter__(self) -> Self:" (progn (setq-local abi--tempel-indent (current-indentation)) "")
           n> "return self" n n (make-string abi--tempel-indent ?\s)
           "def __exit__(self, exc_type: type[BaseException] | None, exc: BaseException | None, tb: TracebackType | None) -> None:"
           n> p)

;; Control flow
(fori      "for " (p "i") ", " p " in enumerate(" p "):" n> r>)
(forkv     "for " (p "k") ", " (p "v") " in " p ".items():" n> r>)
(forz      "for " p ", " p " in zip(" p ", " p "):" n> r>)
(try       "try:" (progn (setq-local abi--tempel-indent (current-indentation)) "")
           n> r> n (make-string abi--tempel-indent ?\s) "except " (p "Exception") " as e:" n> p)
(with      "with " p " as " p ":" n> r>)
(match     "match " (progn (setq-local abi--tempel-indent (current-indentation)) "") p ":"
           n> "case " p ":" n> r>
           n (make-string (+ abi--tempel-indent python-indent-offset) ?\s) "case _:" n> "pass")

;; Misc
(annotations "from __future__ import annotations")
(logger    "logger = logging.getLogger(__name__)")
(print     "print(f\"{" r "=}\")")
