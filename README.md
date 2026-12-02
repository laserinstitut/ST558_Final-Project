# ST558 Final Project · Melbourne Housing Prices

This project compares a regression tree and a random forest for predicting Melbourne property sale prices. The random forest performed better on the test set (RMSE of AUD 400,692) and was refitted on all 27,247 usable records for the prediction API.

[View the modeling report](https://laserinstitut.github.io/ST558_Final-Project/)

## Run the API locally

From the project folder, render `index.qmd` to generate `melbourne_model.rds`, then build and start the Docker container.

```bash
quarto render index.qmd
docker build -t melbourne-housing-api .
docker run -d --rm --name melbourne-api -p 127.0.0.1:8000:8000 melbourne-housing-api
```

Open [Swagger UI](http://127.0.0.1:8000/__docs__/) or test the endpoints in your terminal.

```bash
curl -fsS 'http://127.0.0.1:8000/pred?Rooms=3&Distance=8.5&Bathroom=2&Landsize=450&BuildingArea=140'
curl -fsS 'http://127.0.0.1:8000/info'
```

`/pred` returns the predicted sale price in AUD and uses dataset means for omitted inputs. `/info` returns the author’s name and the report URL.