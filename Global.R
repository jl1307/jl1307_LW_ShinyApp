#################################################################
## Practical 6 for GEOM184 - Open Source GIS ##
## 14/11/2025 ##
## Creating a ShinyApp ##
## Global.R ##
## code by Diego Panici (d.panici@exeter.ac.uk) ##
#################################################################

# G1 Load large wood, river, and bridge data ----
lw_points <- st_read("LargeWood.shp")
river <- st_read("RiverIsonzo.shp")
bridges <- st_read("Bridges_Snapped.shp")
#Convert vectors to CRS 4326
lw_points <- st_transform(lw_points, crs = 4326)
river <- st_transform(river, crs = 4326)
bridges <- st_transform(bridges, crs = 4326)

#Read in Bridge icon
BridgeIcon <- makeIcon(
  iconUrl = "Bridge2.png",
  iconWidth = 32,
  iconHeight = 32
)

#Read in and transform intervention points
catchers <- st_read("LW_Interventions.shp")
catchers <- st_transform(catchers, crs = 4326)

#Read in and transform cluster data
clusters <- st_read("LW_KCluster2.gpkg")
clusters <- st_transform(clusters, crs = 4326)

# Dynamically generate colours based on number of unique clusters
num_clusters <- length(unique(clusters$CLUSTER_ID))
pal_clusters <- colorFactor(palette = colorRampPalette(brewer.pal(12, "Paired"))(num_clusters),
                            domain = clusters$CLUSTER_ID)

#Read in and project heatmap
heatmap <- rast("LW_HeatmapRaster2.tif")
heatmap <- project(heatmap, crs(river))
pal_heatmap <- colorNumeric(palette = "viridis", domain = na.omit(values(heatmap)), na.color = "transparent")
heatmap <- raster(heatmap)

slope <- rast("Slope.tif")
slope <- project(slope, crs(river))
pal_slope <- colorNumeric(palette = "Reds", domain = na.omit(values(slope)), na.color = "transparent")

UpstreamZones <- st_read("Upstream_Zones.shp")
UpstreamZones <- st_transform(UpstreamZones, crs = 4326)
pal_zones <- colorNumeric(palette = "Reds", domain = UpstreamZones$lw_cont)
