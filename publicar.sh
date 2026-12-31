# Publica o jogo na internet pelo seu GitHub. Uso: bash publicar.sh
set -e
cd "$(dirname "$0")"
gh auth status >/dev/null 2>&1 || { echo "Entre primeiro: gh auth login -h github.com -p https -w -s workflow"; exit 1; }
gh auth setup-git
U=$(gh api user --jq .login)
R=easy-poker-web
URL="https://$(echo "$U" | tr 'A-Z' 'a-z').github.io/$R/"
sed -i "s#__URL__#$URL#g" index.html
[ -d .git ] || git init -q -b main
git config user.name "Easy Poker"
git config user.email "easypoker@example.com"
git add -A
git commit -q --allow-empty -m "Easy Poker"
if git remote get-url origin >/dev/null 2>&1; then git push -u origin main
else gh repo create $R --public --source=. --remote=origin --push; fi
if ! gh api "repos/$U/$R/pages" >/dev/null 2>&1; then
  gh api -X POST "repos/$U/$R/pages" -f 'source[branch]=main' -f 'source[path]=/' >/dev/null || { echo "Nao consegui ligar o GitHub Pages. Mande este print para o Claude."; exit 1; }
fi
echo "Enviado. Esperando o link entrar no ar..."
for i in $(seq 1 40); do
  if curl -fsS -o /dev/null "$URL" 2>/dev/null; then echo; echo "PRONTO! Seu link:"; echo "$URL"; exit 0; fi
  sleep 6
done
echo "O link ainda esta sendo preparado. Tente abrir daqui a alguns minutos:"; echo "$URL"
