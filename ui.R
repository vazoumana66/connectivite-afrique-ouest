graphique <- function(id, titre, largeur = 6, hauteur = 380) {
  box(title = titre, width = largeur, plotlyOutput(id, height = hauteur))
}

dashboardPage(
  skin = "green",
  dashboardHeader(title = "Connectivité"),

  dashboardSidebar(
    sidebarMenu(
      menuItem("Vue d'ensemble", tabName = "ensemble", icon = icon("gauge")),
      menuItem("Évolution", tabName = "evolution", icon = icon("chart-line")),
      menuItem("Comparaison", tabName = "comparaison", icon = icon("scale-balanced")),
      menuItem("Statistiques", tabName = "statistiques", icon = icon("calculator")),
      menuItem("Données", tabName = "donnees", icon = icon("table"))
    ),
    hr(),
    checkboxGroupInput("pays", "Pays", choices = liste_pays, selected = liste_pays),
    sliderInput("periode", "Période", min = annees[1], max = annees[2],
                value = annees, step = 1, sep = "")
  ),

  dashboardBody(
    tags$head(tags$style(HTML("
      .skin-green .main-header .navbar, .skin-green .main-header .logo,
      .skin-green .main-header .logo:hover { background-color: #2F6B4F; }
      .small-box.bg-orange { background-color: #B5652B !important; }
      .small-box.bg-green { background-color: #2F6B4F !important; }
      .small-box.bg-yellow { background-color: #A8861C !important; }
      .small-box.bg-blue { background-color: #4F7CAC !important; }
    "))),
    tabItems(
      tabItem("ensemble",
        fluidRow(lapply(seq_along(liste_pays), function(i) valueBoxOutput(paste0("carte_", i), width = 3))),
        fluidRow(
          graphique("ensemble_internautes", "Internautes"),
          graphique("ensemble_mobiles", "Abonnements mobiles")
        )
      ),
      tabItem("evolution",
        fluidRow(box(width = 12, selectInput("indicateur", "Indicateur", indicateurs, width = "50%"))),
        fluidRow(
          graphique("evolution", "Évolution"),
          graphique("barres", "Dernière valeur connue")
        ),
        fluidRow(graphique("chaleur", "Par pays et par année", 12, 280))
      ),
      tabItem("comparaison",
        fluidRow(
          box(width = 6, selectInput("axe_x", "Axe horizontal", indicateurs, selected = pib)),
          box(width = 6, selectInput("axe_y", "Axe vertical", indicateurs, selected = internautes))
        ),
        fluidRow(graphique("trajectoires", "Trajectoire des pays, année par année", 12, 480))
      ),
      tabItem("statistiques",
        fluidRow(
          box(width = 12, selectInput("indicateur_croissance", "Indicateur", indicateurs, width = "50%"))),
        fluidRow(graphique("croissance", "Croissance annuelle moyenne", 12, 280)),
        fluidRow(
          graphique("correlations", "Corrélations entre les niveaux"),
          graphique("correlations_variations", "Corrélations entre les variations annuelles")
        )
      ),
      tabItem("donnees",
        fluidRow(box(width = 12, downloadButton("telecharger", "Télécharger en CSV"), br(), br(),
                     DTOutput("tableau"))))
    )
  )
)
