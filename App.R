#################################################################
## Practical 6 for GEOM184 - Open Source GIS ##
## 14/11/2025 ##
## Creating a ShinyApp ##
## App.R ##
## code by Diego Panici (d.panici@exeter.ac.uk) ##
#################################################################

#setwd("C:/LocalData/jl1307/GEOM184/Prac6")

##Part1 - Install and load packages
#Install packages
install.packages("shiny")
install.packages("leaflet")
install.packages("sf")
install.packages("raster")
install.packages("ggplot2")
install.packages("ggiraph")
install.packages("RColorBrewer")
install.packages("terra")
install.packages("leafem")

# Load packages ----
library(shiny)
library(leaflet)
library(sf)
library(raster)
library(ggplot2)
library(ggiraph)
library(RColorBrewer)
library(terra)
library(leafem)

#Increase maximum file size allowance
options(shiny.maxRequestSize = 1000 * 1024^2)

## Part 2 - Add main app structure
# Run global script containing all your relevant data ----
source("Global.R")
# Define UI for visualisation ----
source("UI.R")
ui <- navbarPage("Instream large wood on the River Isonzo", id = 'nav',
                  tabPanel("Map",
                            div(class="outer",
                                leafletOutput("map", height = "calc(100vh - 70px)")
                            )
                  )
)
# Define the server that performs all necessary operations ----
server <- function(input, output, session){
  source("Server.R", local = TRUE)
}
# Run the application ----
shinyApp(ui, server)