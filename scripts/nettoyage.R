# Assemble les fichiers bruts en un tableau unique : data/connectivite.csv.
# À exécuter depuis la racine du projet.

library(tidyverse)

noms_pays <- c("Côte d'Ivoire" = "Côte d'Ivoire", "Cote d'Ivoire" = "Côte d'Ivoire",
               "Ghana" = "Ghana", "Mali" = "Mali", "Senegal" = "Sénégal")

lire <- function(fichier) {
  read_csv(file.path("data/brutes", fichier), col_types = cols(.default = "c"), na = c("", "-")) %>%
    pivot_longer(-Economy, names_to = "annee", values_to = "valeur") %>%
    transmute(pays = noms_pays[Economy], annee = as.integer(annee),
              valeur = as.numeric(str_remove(valeur, "%")))
}

population <- rename(lire("population.csv"), population = valeur)

# Les abonnements mobiles sont fournis en nombre : ils sont ramenés à 100 habitants
# pour pouvoir comparer des pays de tailles différentes.
pour_100 <- function(donnees) {
  donnees %>%
    left_join(population, by = c("pays", "annee")) %>%
    mutate(valeur = 100 * valeur / population) %>%
    select(-population)
}

connectivite <- bind_rows(
  "Internautes (% de la population)" = lire("internautes.csv"),
  "Abonnements mobiles (pour 100 habitants)" = pour_100(lire("abonnements_mobiles.csv")),
  "Haut débit mobile (pour 100 habitants)" = pour_100(lire("haut_debit_mobile.csv")),
  "Haut débit fixe (pour 100 habitants)" = lire("haut_debit_fixe.csv"),
  "PIB par habitant (dollars)" = lire("pib_par_habitant.csv"),
  .id = "indicateur"
) %>%
  filter(!is.na(valeur)) %>%
  arrange(indicateur, pays, annee)

stopifnot(n_distinct(connectivite$pays) == 4, !anyNA(connectivite))

write_csv(connectivite, "data/connectivite.csv")
