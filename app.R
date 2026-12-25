
library(shiny)

# Load the ui and server functions from separate R scripts

source("ui.R")
source("server.R")

# Create the Shiny app object
shinyApp(ui = ui, server = server)