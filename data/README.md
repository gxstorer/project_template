# About the data

The data isn't on GitHub, so use this page to help your coauthors, and yourself a year from now, understand what it is and where to find it. Replace the example with your own.

Don't write anything private here, such as names, passwords, or a link that lets anyone open the data.

## Where to get it

- **Where it's kept:** the example is already in `original_data`. For your project, write the name of the shared drive or folder.
- **Who to ask for access:**
- **Who is allowed to use it:** any rules from your ethics review (IRB) or data agreement.

Copy the files into `original_data`, and don't edit them. If something needs to be fixed, fix it in `01_clean.do`, so that there is a record of what changed and why.

## Original files

| File | What it is | Where it came from | Date received | One row is |
|---|---|---|---|---|
| `example_cars.csv` | Prices and features of 74 cars from 1978 | The `auto` dataset that comes with Stata | December 2026 | One car |

## Variables

List the variables that you use in the paper.

| Variable | What it means | Units or values | Created in `01_clean.do`? |
|---|---|---|---|
| `make` | Brand and model. Each car appears once | Text | |
| `price` | Price | US dollars | |
| `mpg` | Gas mileage | Miles per gallon | |
| `rep78` | Repair record in 1978. Missing for 5 cars | 1 to 5 | |
| `headroom` | Headroom | Inches | |
| `trunk` | Trunk space | Cubic feet | |
| `weight` | Weight | Pounds | |
| `length` | Length | Inches | |
| `turn` | Turn circle | Feet | |
| `displacement` | Engine size | Cubic inches | |
| `gear_ratio` | Gear ratio | Number | |
| `foreign` | Where the car is from | 0 = domestic, 1 = foreign | Yes, from text |
| `brand` | Brand | One number for each brand | Yes, from `make` |
| `model` | Model | One number for each model | Yes, from `make` |
