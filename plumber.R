library(tidymodels)

model <- readRDS("melbourne_model.rds")

predictors <- c("Rooms", "Distance", "Bathroom", "Landsize", "BuildingArea")

housing <- readr::read_csv(
  "data/Melbourne_housing_FULL.csv",
  show_col_types = FALSE
) |>
  filter(is.finite(Price), Price > 0) |>
  select(all_of(predictors))

predictor_means <- vapply(housing, mean, numeric(1), na.rm = TRUE)

#* Predict the sale price of a Melbourne property in AUD
#* @param Rooms Number of rooms. Defaults to the dataset mean.
#* @param Distance Distance from the central business district in km. Defaults to the dataset mean.
#* @param Bathroom Number of bathrooms. Defaults to the dataset mean.
#* @param Landsize Land size in square meters. Defaults to the dataset mean.
#* @param BuildingArea Building area in square meters. Defaults to the dataset mean.
#* @get /pred
#* @serializer unboxedJSON
function(res, Rooms = NULL, Distance = NULL, Bathroom = NULL,
         Landsize = NULL, BuildingArea = NULL) {
  inputs <- list(
    Rooms = Rooms,
    Distance = Distance,
    Bathroom = Bathroom,
    Landsize = Landsize,
    BuildingArea = BuildingArea
  )
  
  values <- predictor_means
  
  for (name in predictors) {
    input <- inputs[[name]]
    if (is.null(input)) next
    
    value <- suppressWarnings(as.numeric(input))
    if (length(value) != 1L || !is.finite(value) || value < 0) {
      res$status <- 400L
      return(list(error = paste(name, "must be a single nonnegative number.")))
    }
    values[[name]] <- value
  }
  
  property <- tibble::as_tibble_row(as.list(values))
  prediction <- predict(model, new_data = property)
  list(predicted_price_aud = prediction$.pred[[1]])
}

# Example 1. Predict using all five defaults.
# curl 'http://127.0.0.1:8000/pred'
# Example 2. Supply two predictors and use defaults for the other three.
# curl 'http://127.0.0.1:8000/pred?Rooms=3&Distance=8.5'
# Example 3. Supply all five predictors.
# curl 'http://127.0.0.1:8000/pred?Rooms=3&Distance=8.5&Bathroom=2&Landsize=450&BuildingArea=140'

#* Return the author and the rendered project URL
#* @get /info
#* @serializer unboxedJSON
function() {
  list(
    name = "Daria Smyslova",
    github_pages_url = "https://laserinstitut.github.io/ST558_Final-Project/"
  )
}