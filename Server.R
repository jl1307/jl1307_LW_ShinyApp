#################################################################
## Practical 6 for GEOM184 - Open Source GIS ##
## 14/11/2025 ##
## Creating a ShinyApp ##
## Server.R ##
## code by Diego Panici (d.panici@exeter.ac.uk) ##
#################################################################

# S1 Render leaflet map ----
# Leaflet map output
output$map <- renderLeaflet({
  
  leaflet() %>% 
    
    setView(lng=13.533545, lat=45.850065, zoom=11.3) %>%
    # Add Basemap
    addProviderTiles (providers$OpenStreetMap, group = "Colour") %>%
    # Add river
    addPolylines(data = river, color = "blue", weight = 2, opacity = 0.8, group = "River") %>%
    # Add Bridges
    addMarkers(data = bridges,
               icon = BridgeIcon,
               popup = ~paste("<b>Bridge Name:</b>", Name,
                              "<br><b>Large Wood Upstream:</b>", LW_pstr),
               group = "Bridges") %>%
    # Add catchers
    addCircleMarkers(data = catchers,
               color = "darkred",
               fillColor="red",
               fillOpacity=0.8,
               weight = 1,
               radius =5,
               stroke = TRUE,
               group = "Catchers") %>%
    # Add popups for large wood points
    addCircleMarkers(data = clusters,
                fillColor = ~pal_clusters(CLUSTER_ID),
                color = "black",
                weight = 1,
                radius = 5,
                stroke = TRUE,
                fillOpacity = 0.7,
                popup = ~paste("<b>Type:</b>", LW_Type,
                              "<br><b>Imagery used:</b>", Imagery_Used,
                              "<br><b>Cluster ID:</b>", CLUSTER_ID),
                group = "Large Wood Clusters") %>%
    #Display slope
    addRasterImage(slope, project = TRUE, colors = pal_slope, opacity = 0.9, group = "Slope") %>%
    #Display heatmap 
    addRasterImage(heatmap, project = TRUE, colors = pal_heatmap, opacity = 0.7, group = "Heatmap") %>%
    #Display zones
    addPolygons(data = UpstreamZones,
                fillColor = ~pal_zones(lw_cont),
                fillOpacity = 1,
                color = "black",
                weight = 1,
                group = "Large Wood Zones") %>%
    #Allow layer selecting/deselecting
    addLayersControl(
      baseGroups = c("Colour"),
      overlayGroups = c("River", "Bridges", "Large Wood Clusters", "Catchers", "Slope",  "Large Wood Zones", "Heatmap"),
      options = layersControlOptions(collapsed = FALSE) 
    ) 
})
#Hide certain layers on startup
observe({
  leafletProxy("map") %>%
    hideGroup("Slope") %>%
    hideGroup("Large Wood Zones") %>%
    hideGroup("Heatmap") %>%
    hideGroup("Catchers")
})
#Add dynamic legend for each layer
observe({
  visible_groups <- input$map_groups  # groups currently visible
  proxy <- leafletProxy("map") %>% clearControls()
  if ("Slope" %in% visible_groups) {
    proxy <- proxy %>% addLegend(
      position = "bottomleft",
      pal = pal_slope,
      values = values(slope),
      title = "Slope Angle"
    )
  }
  if ("Heatmap" %in% visible_groups) {
    proxy <- proxy %>% addLegend(
      position = "bottomleft",
      pal = pal_heatmap,
      values = values(heatmap),
      title = "Heatmap Intensity"
    )
    proxy <- proxy %>% addImageQuery(
      heatmap,
      layerId = "Heatmap",
      prefix = "Value: ",
      digits = 2,
      position = "topright",
      type = "mousemove", # Show values on mouse movement
      options = queryOptions(position = "bottomright"), # Remove the TRUE text
      group = "Heatmap"
    ) 
  }
  if ("River" %in% visible_groups) {
    line_legend <- "
      <div style='background:white; padding:5px; border-radius:5px;'>
        <div style='display:flex; align-items:center;'>
          <div style='width:40px; height:4px; background:blue; margin-right:5px;'></div> River Isonzo
        </div>
      </div>"
    proxy <- proxy %>% addControl(html = line_legend, position = "topright")
  }
  if ("Large Wood Clusters" %in% visible_groups) {
    proxy <- proxy %>% addLegend(
      position = "topright",
      pal = pal_clusters,
      values = clusters$CLUSTER_ID,
      title = "Large Wood Clusters"
    )
  }
  if ("Catchers" %in% visible_groups) {
    proxy <- proxy %>% addLegend(
      position = "topright",
      colors = "Red",
      labels = "Large Wood catchers",
    )
  }
  if ("Large Wood Zones" %in% visible_groups) {
    proxy <- proxy %>% addLegend(
      position = "topright",
      pal = pal_zones,        
      values = UpstreamZones$lw_cont,
      title = "Large Wood Count Upstream"
    )
  }
})

