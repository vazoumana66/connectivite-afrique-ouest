# Connectivité numérique en Afrique de l'Ouest

Accès à Internet et au téléphone mobile en Côte d'Ivoire, au Ghana, au Mali et au Sénégal de 2000 à 2024, avec une application R Shiny.

📄 [Rapport](rapport.pdf) · 💻 [Application](ui.R) · 🧹 [Nettoyage](scripts/nettoyage.R)

![Vue d'ensemble de l'application](images/tableau_de_bord.png)

## Résultats

**La Côte d'Ivoire a le PIB par habitant le plus élevé et le plus d'abonnements mobiles, mais seulement 41 % d'internautes.**

| Dernière valeur connue | Côte d'Ivoire | Ghana | Mali | Sénégal |
| --- | --- | --- | --- | --- |
| Internautes | 41 % | **72 %** | 37 % | 60 % |
| Abonnements mobiles pour 100 habitants | **184** | 114 | 112 | 124 |
| Haut débit mobile pour 100 habitants | 108 | 65 | 61 | **109** |
| PIB par habitant | **2 728 $** | 2 391 $ | 1 095 $ | 1 773 $ |

Les valeurs datent de 2024, sauf les abonnements mobiles du Mali (2022).

## L'application

- **Vue d'ensemble** : internautes et abonnements mobiles par pays
- **Évolution** : courbes, dernière valeur et carte de chaleur pour cinq indicateurs
- **Comparaison** : trajectoire des pays entre deux indicateurs
- **Statistiques** : croissance annuelle moyenne et corrélations
- **Données** : tableau et téléchargement en CSV

![Richesse et accès à Internet](images/comparaison.png)

## Lancer l'application

```r
install.packages(c("tidyverse", "shiny", "shinydashboard", "plotly", "DT"))
shiny::runApp()
```

## Outils

R · tidyverse · ggplot2 · Plotly · Shiny

## Auteurs

KANTE Vazoumana · OULOBO Elmas Trésor  
Master 1 Data Science & IA, Université Félix Houphouët-Boigny

Données : Union internationale des télécommunications, Banque mondiale, Our World in Data
