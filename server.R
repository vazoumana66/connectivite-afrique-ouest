function(input, output, session) {

  donnees <- reactive({
    req(input$pays)
    filter(connectivite, pays %in% input$pays, between(annee, input$periode[1], input$periode[2]))
  })

  interactif <- function(graphe) {
    renderPlotly(ggplotly(graphe() + theme_connectivite()) %>%
                   layout(legend = list(orientation = "h", y = -.2, title = list(text = ""))))
  }

  lapply(seq_along(liste_pays), function(i) {
    output[[paste0("carte_", i)]] <- renderValueBox({
      d <- filter(derniere_valeur(connectivite, internautes), pays == liste_pays[i])
      valueBox(paste(round(d$valeur), "%"), paste0("d'internautes, ", d$pays, " (", d$annee, ")"),
               icon = icon("wifi"), color = c("orange", "green", "yellow", "blue")[i])
    })
  })

  output$ensemble_internautes <- interactif(reactive(courbe_evolution(donnees(), internautes)))
  output$ensemble_mobiles <- interactif(reactive(courbe_evolution(donnees(), mobiles)))

  output$evolution <- interactif(reactive(courbe_evolution(donnees(), input$indicateur)))
  output$barres <- interactif(reactive(barres_pays(donnees(), input$indicateur)))
  output$chaleur <- interactif(reactive(chaleur(donnees(), input$indicateur)))

  output$trajectoires <- interactif(reactive({
    validate(need(input$axe_x != input$axe_y, "Choisir deux indicateurs différents."))
    trajectoires(donnees(), input$axe_x, input$axe_y)
  }))

  output$croissance <- interactif(reactive(
    barres_croissance(donnees(), input$indicateur_croissance, input$periode[1], input$periode[2])))
  output$correlations <- interactif(reactive(matrice_correlations(donnees())))
  output$correlations_variations <- interactif(reactive(matrice_correlations(donnees(), TRUE)))

  output$tableau <- renderDT(
    transmute(donnees(), Pays = pays, Année = annee, Indicateur = indicateur, Valeur = round(valeur, 2)),
    rownames = FALSE)

  output$telecharger <- downloadHandler(
    filename = "connectivite.csv",
    content = function(fichier) write_csv(donnees(), fichier))
}
