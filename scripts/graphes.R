# Données, calculs et fonctions graphiques partagés par l'application et le rapport.

library(tidyverse)
library(plotly)

connectivite <- read_csv("data/connectivite.csv", show_col_types = FALSE)

internautes <- "Internautes (% de la population)"
mobiles <- "Abonnements mobiles (pour 100 habitants)"
haut_debit_mobile <- "Haut débit mobile (pour 100 habitants)"
haut_debit_fixe <- "Haut débit fixe (pour 100 habitants)"
pib <- "PIB par habitant (dollars)"

indicateurs <- c(internautes, mobiles, haut_debit_mobile, haut_debit_fixe, pib)
indicateurs_numeriques <- setdiff(indicateurs, pib)
liste_pays <- sort(unique(connectivite$pays))
annees <- range(connectivite$annee)

couleurs_pays <- c("Côte d'Ivoire" = "#B5652B", "Ghana" = "#2F6B4F",
                   "Mali" = "#C9A227", "Sénégal" = "#4F7CAC")

nombre <- scales::label_number(big.mark = "\u202f", decimal.mark = ",")

theme_connectivite <- function(taille = 11, police = "") {
  theme_minimal(base_size = taille, base_family = police) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = "grey92", linewidth = .3),
      axis.title = element_text(colour = "grey35", size = rel(.9)),
      axis.text = element_text(colour = "grey25"),
      legend.position = "bottom", legend.title = element_blank()
    )
}

# Dernière valeur connue de chaque pays pour un indicateur.
derniere_valeur <- function(donnees, choix) {
  donnees %>%
    filter(indicateur == choix) %>%
    group_by(pays) %>%
    slice_max(annee, n = 1) %>%
    ungroup()
}

courbe_evolution <- function(donnees, choix) {
  donnees %>%
    filter(indicateur == choix) %>%
    ggplot(aes(annee, valeur, colour = pays)) +
    geom_line(linewidth = .8) +
    scale_colour_manual(values = couleurs_pays) +
    scale_y_continuous(labels = nombre, limits = c(0, NA)) +
    labs(x = NULL, y = choix)
}

barres_pays <- function(donnees, choix) {
  derniere_valeur(donnees, choix) %>%
    mutate(pays = paste0(pays, " (", annee, ")")) %>%
    ggplot(aes(valeur, reorder(pays, valeur))) +
    geom_col(fill = "#2F6B4F", width = .62) +
    scale_x_continuous(labels = nombre) +
    labs(x = choix, y = NULL)
}

chaleur <- function(donnees, choix) {
  donnees %>%
    filter(indicateur == choix) %>%
    ggplot(aes(annee, fct_rev(pays), fill = valeur)) +
    geom_tile() +
    scale_fill_gradient(low = "#EEF3F0", high = "#1F4D38", labels = nombre) +
    scale_x_continuous(expand = c(0, 0)) +
    labs(x = NULL, y = NULL, fill = "")
}

# Trajectoire de chaque pays entre deux indicateurs, année après année.
trajectoires <- function(donnees, choix_x, choix_y) {
  donnees %>%
    filter(indicateur %in% c(choix_x, choix_y)) %>%
    mutate(axe = if_else(indicateur == choix_x, "x", "y")) %>%
    select(pays, annee, axe, valeur) %>%
    pivot_wider(names_from = axe, values_from = valeur) %>%
    drop_na() %>%
    arrange(pays, annee) %>%
    ggplot(aes(x, y, colour = pays, group = pays, text = annee)) +
    geom_path(linewidth = .5, alpha = .6) +
    geom_point(size = 1.3) +
    scale_colour_manual(values = couleurs_pays) +
    scale_x_continuous(labels = nombre) +
    scale_y_continuous(labels = nombre) +
    labs(x = choix_x, y = choix_y)
}

# Croissance annuelle moyenne entre la première et la dernière valeur de la période.
croissance <- function(donnees, choix, debut, fin) {
  donnees %>%
    filter(indicateur == choix, between(annee, debut, fin), valeur > 0) %>%
    group_by(pays) %>%
    filter(n() > 1) %>%
    summarise(debut = min(annee), fin = max(annee),
              croissance = 100 * ((valeur[annee == max(annee)] / valeur[annee == min(annee)])^
                                    (1 / (max(annee) - min(annee))) - 1))
}

barres_croissance <- function(donnees, choix, debut, fin) {
  croissance(donnees, choix, debut, fin) %>%
    mutate(pays = paste0(pays, " (", debut, "-", fin, ")")) %>%
    ggplot(aes(croissance, reorder(pays, croissance))) +
    geom_col(fill = "#B5652B", width = .62) +
    scale_x_continuous(labels = nombre) +
    labs(x = "Croissance annuelle moyenne (%)", y = NULL)
}

# Corrélations entre indicateurs, en niveau ou en variation d'une année sur l'autre.
correlations <- function(donnees, variations = FALSE) {
  tableau <- donnees %>%
    pivot_wider(names_from = indicateur, values_from = valeur) %>%
    arrange(pays, annee)
  if (variations) {
    tableau <- tableau %>%
      group_by(pays) %>%
      mutate(across(all_of(indicateurs), ~ .x - lag(.x))) %>%
      ungroup()
  }
  cor(tableau[indicateurs], use = "pairwise.complete.obs")
}

matrice_correlations <- function(donnees, variations = FALSE) {
  courts <- setNames(c("Internautes", "Mobile", "Débit mobile", "Débit fixe", "PIB"), indicateurs)
  as_tibble(correlations(donnees, variations), rownames = "a") %>%
    pivot_longer(-a, names_to = "b", values_to = "r") %>%
    mutate(a = factor(courts[a], levels = courts), b = factor(courts[b], levels = rev(courts))) %>%
    ggplot(aes(a, b, fill = r)) +
    geom_tile(colour = "white", linewidth = 1) +
    geom_text(aes(label = scales::number(r, .01, decimal.mark = ",")), colour = "grey10", size = 3.2) +
    scale_fill_gradient2(low = "#D9A47E", mid = "#F6F6F4", high = "#7FB096", limits = c(-1, 1)) +
    labs(x = NULL, y = NULL, fill = "") +
    theme(panel.grid = element_blank())
}
