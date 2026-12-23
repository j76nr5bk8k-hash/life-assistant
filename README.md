# Life Assistant

Český rodinný PWA prototyp pro iPhone.

## Funkce
- Úkoly, dokončení a mazání
- Lokální ukládání v prohlížeči
- Návrhy úkolů a ruční schvalování
- Hlasové diktování, pokud jej prohlížeč podporuje
- Rodinný přehled a připravené moduly
- Automatické světlé/tmavé schéma

## Publikování
GitHub Actions workflow v `.github/workflows/pages.yml` nasazuje obsah repozitáře na GitHub Pages po každém pushi. V GitHubu otevři Settings → Pages a ověř, že zdrojem je GitHub Actions.

## Omezení prototypu
AI není napojena na cloudový model; text se mění na návrh úkolu lokálně. Úkoly zůstávají v localStorage tohoto prohlížeče a mezi telefony se nesynchronizují. Nezadávej citlivé údaje.

## Deployment status
Automatické nasazení probíhá přes GitHub Actions. Každý nový commit spouští samostatný deployment.
