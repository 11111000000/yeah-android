# yeah-android

Приватная Android-дистрибуция **Yeah Mobile**: Emacs + busybox + TLS +
агент Yeah предустановлены в один APK. Управляется методом math-coding
(schema 7): цель и реестр утверждений — `spec.json`, волны — `waves/`,
план — [PLAN.md](PLAN.md).

- **Волны:** i141 скелет APK+busybox → i142 TLS (openssl) → i143 payload
  → i144 Yeah Mobile v0.1 → i145 git → i146 мобильный UI-слой.
- **Родительский проект:** [11111000000/yeah](https://github.com/11111000000/yeah)
- **Дисциплина:** при появлении в APK кода третьих сторон (busybox, git) —
  GPL-дисциплина (NOTICE, исходники).
