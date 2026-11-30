library(tidymodels)

model <- readRDS("melbourne_model.rds")

#* Predict the sale price of a Melbourne property
#* @get /predict
#* @serializer unboxedJSON
function(Rooms = NA, Distance = NA, Bathroom = NA,
         Landsize = NA, BuildingArea = NA, res) {
  inputs <- list(
    Rooms = Rooms,
    Distance = Distance,
    Bathroom = Bathroom,
    Landsize = Landsize,
    BuildingArea = BuildingArea
  )
  
  values <- vapply(inputs, function(value) {
    if (length(value) != 1L) return(NA_real_)
    suppressWarnings(as.numeric(value))
  }, numeric(1))
  
  if (any(!is.finite(values) | values < 0)) {
    res$status <- 400L
    return(list(error = "Provide one nonnegative number for each predictor."))
  }
  
  property <- tibble::as_tibble_row(as.list(values))
  prediction <- predict(model, new_data = property)
  
  list(predicted_price_aud = prediction$.pred[[1]])
}