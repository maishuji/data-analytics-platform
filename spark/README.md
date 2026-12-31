# Search terms and sales forecast (Spark)

Part 6 of the capstone: one notebook, `softcart_analytics.ipynb`, that analyses 10,000
search terms and predicts the 2023 sales with the model supplied by the course.

## Run it

From the repository root:

```sh
mkdir -p data/spark
docker compose build spark
docker compose run --rm -T spark > data/spark/softcart_analytics.ipynb
```

The container downloads the data and the model, runs every cell, and writes the notebook
with its outputs to `data/spark/`. It stops with an error if a cell fails.

## Results

| Search term | Searches |
|---|---:|
| mobile 6 inch | 2,312 |
| mobile 5g | 2,301 |
| mobile latest | 1,327 |
| laptop | 935 |
| tablet wifi | 896 |

`gaming laptop` was searched 499 times. The predicted sales for 2023 are **175.17**.

## Choices and limits

- The course saved the model with Spark 2.4.3. It loads in the pinned Spark 3.5.10.
- The model is a straight line on the year: sales = 6.5226 × year − 13,019.99. The course
  gives neither the unit of the sales nor the accuracy of the model.
- Spark runs in local mode in one container, not on a cluster.
