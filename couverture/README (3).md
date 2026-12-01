# Rapport de couverture backend (JaCoCo)

Le rapport HTML n'a **pas pu être généré** dans l'environnement qui a préparé ce dossier :
l'accès à Maven Central y était bloqué. Dernière mesure documentée dans `docs/tests.md`
(1er novembre 2026) : 40 tests passés, **437 lignes couvertes sur 551 (79,3 %)**, seuil JaCoCo à 70 %.

Pour produire le rapport et le placer ici :

```sh
cd apps/spring-api
./mvnw clean verify          # nécessite MySQL local pour GamesUpApplicationTests (base gamesup_test)
cp -r target/site/jacoco/* ../../couverture/backend/
```
