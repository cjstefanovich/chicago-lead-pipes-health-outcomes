# ***Chicago lead service lines and childhood health outcomes***

I completed this project for DSC 465 Data Visualization, a graduate course in my master's in data science, in Fall 2026. It uses public Chicago data to see whether neighborhood childhood lead rates follow the city's lead service-line inventory, or follow prenatal care, child opportunity, and clinic access more closely.

Chicago has more lead water pipes than any other U.S. city. Its 2025 service-line inventory lists 491,684 lines, and about 84% (412,623) are lead, galvanized requiring replacement (GRR, which can carry trace lead), or suspected lead. The city replaced 7,923 lead lines in the four years ending March 2025, under 1% of its roughly 412,000 lead lines per year, and its plan to finish by 2076 calls for about 8,300 replacements a year starting in 2027. Lead paint and dust in older homes are another common route of exposure.

Lead is a neurotoxin, and no level of lead in a child's blood is known to be safe. Even low exposure is linked to complications with learning, memory, attention, behavior, and speech. Children under six absorb lead especially easily. The CDC uses a blood lead reference value of 3.5 micrograms per deciliter (μg/dL) to flag children whose levels are higher than most U.S. children ages 1-5. It is a screening guide, not a safe cutoff. In this project, an elevated blood lead level (BLL) means 3.5 µg/dL or higher, and the childhood lead rate is the percentage of tested children ages 1-5 with an elevated BLL.

My project asks three questions:

1. Across Chicago, which neighborhoods have higher childhood lead rates and weaker access to health care?
2. Where are the neighborhoods most in need of public health intervention?
3. Which interventions could address the concerns identified in these neighborhoods?

The short version of my finding is that lead-or-suspected pipes are widespread, but elevated childhood lead rates track more closely with prenatal care and child opportunity than with pipe inventory alone. Prioritizing neighborhoods therefore requires more than looking at where the lead pipes are.

## **Methodology**

I joined four data sources on Chicago's 77 community areas. Each point or map tile in the visualizations represents one of these neighborhoods.

### **Data:**

| Dataset | Source | Size | Variables used |
|---|---|---|---|
| Water service line inventory | City of Chicago and IL EPA (2025), geocoded by ICN and WBEZ | 491,684 service lines | Pipe latitude/longitude and classification. 739 lines fell outside neighborhood boundaries |
| Community area shapes | City of Chicago Data Portal | 77 polygons | Area names and numbers. I also built equal-area hex tiles |
| Health outcomes and context | Chicago Health Atlas, Chicago Department of Public Health | 77 areas; clinic locations for 35 WIC offices and 187 FQHCs | Childhood lead rate (2023-2025), historical lead rate (1996-2016), first-trimester prenatal care rate, child opportunity index, uninsured rate, population counts, clinic locations |
| Pre-1980 housing occupancy rate | Environmental Justice Index, ATSDR | Census tracts, rolled up to 77 areas | Percent of occupied housing built pre-1980, used as a proxy for lead paint exposure risk |

The main variables are:

| Variable | Description | Summary |
|---|---|---|
| Childhood lead rate | Percent of tested children ages 1-5 with BLL ≥ 3.5 μg/dL | Median 1.95%, mean 2.65%, max 9.54%. Four areas are 0% |
| Count of children with elevated BLLs | Tested children ages 1-5 with BLL ≥ 3.5 μg/dL | Total 1,756, median 10, mean 22.8, max 148 |
| Children tested | Elevated count / (rate / 100) | Range 57-2,565 among areas with usable rates |
| Historical lead rate | Percent of tested children with BLL ≥ 10 μg/dL, 1996-2016 | Median 0.4%, mean 0.5%, max 2.3% |
| Service line class | Lead, GRR, suspected lead, not lead | Lead 30.7%, suspected 51.1%, GRR 2.1%, not lead 16.1% |
| Lead-or-suspected pipe share | Percent of an area's pipes that are lead or suspected lead | Median 86.05%, mean 77.9%, range 10.95-95.15% |
| Pre-1980 housing occupancy rate | Percent of occupied housing built pre-1980 | Median 87.1%, mean 81.1%, range 29.8-98.2% |
| First-trimester prenatal care rate | Percent of births with care starting in the first trimester | Median 67.1%, mean 68.4%, range 54.8-85.7% |
| Child opportunity index | Health and environment part of the Child Opportunity Index 3.0 | Median 26.9, mean 31.5, range 4.93-89.71 |
| Uninsured rate | Percent of residents without health insurance | Median 9.0%, mean 9.5%, range 1.8-19.3% |
| Clinic access | WIC offices + FQHCs per 10,000 residents | Median 0.65, mean 0.85, max 4.32. 24 areas have 0 |
| Population | Total residents in an area | Median 29,219; mean 35,111; range 2,293-102,825 |

Most areas share a high lead-or-suspected pipe share: the median is 86%, and 60 of 77 areas are at or above 70%. That share has a very strong correlation with the pre-1980 housing rate (*r* = 0.94), so pipe share and older housing cannot be separated at neighborhood grain. Elevated childhood BLL rate is different. It is only moderately tied to pipe share (*r* = 0.32), and much more strongly tied to first-trimester prenatal care (*r* = -0.65) and child opportunity (*r* = -0.57). Historical elevated rates still correlate with the current rate (*r* = 0.63). The variables that carry my conclusions are elevated childhood BLL rate and counts, lead-or-suspected pipe share, prenatal care rate, child opportunity index, and clinic access.

### **Unit of analysis and limits:**

All joined measures are summarized for Chicago's 77 community areas. Rates reflect children who were tested and reported to the Chicago Department of Public Health, so a 0% high-BLL rate can reflect a lack of screening or reporting rather than no exposure. Four areas have a 0% rate: Edison Park, Armour Square, Fuller Park, and Mount Greenwood. I treat relationships as associations to investigate further, not as proof that any one factor directly raises or lowers BLL rates.

### **Data preparation:**

I cleaned and joined the data in R. I assigned each of the 491,684 pipes to a neighborhood by location; 739 fell outside neighborhood boundaries. For each area, I counted pipes by class, calculated the lead-or-suspected pipe share, counted WIC and FQHC locations per 10,000 residents, rolled census-tract housing age up to the neighborhood using pipe locations, and derived the number of children tested as elevated count divided by rate.

This repository contains the project code in `code/` and the report figures in `report_figures/`. The cleaning scripts were written to run from `code/` and to read and write a `data/` folder beside it.

1. Place the raw downloads in `data/raw_data/` and extract any zipped folders. Other raw files are unchanged from their download source.
2. Run `clean_project_data.R` to clean the source data and write the files in `data/clean_data/`.
3. Knit `chicago_lead_health_story.Rmd` for the visualizations and statistics. The Shiny EDA explorer is in the chunk titled `eda-shiny`.

| File | What it does |
|---|---|
| `chicago_lead_health_story.Rmd` | Loads cleaned data, builds exploratory visualizations, runs the Shiny explorer, builds explanatory visualizations, and calculates statistics |
| `clean_project_data.R` | Runs all data-preparation scripts and writes the cleaned data folder |
| `load_cleaned_data.R` | Reads cleaned data files for the notebook |
| `prepare_community_areas.R` | Converts the neighborhood shape CSV into GeoJSON polygons |
| `prepare_service_lines.R` | Cleans pipe points, assigns them to neighborhoods, and gets class counts |
| `prepare_health_atlas.R` | Removes metadata rows and standardizes neighborhood names |
| `prepare_atlas_points.R` | Gets WIC and FQHC points and counts them by area |
| `prepare_eji.R` | Rolls census-tract housing data up to the neighborhood level |
| `prepare_hex_tiles.R` | Creates one equal-area hex polygon per neighborhood |

The companion code listing from the course appendix matches these files. The full R source is in the repository rather than repeated here.

### **Exploratory analysis:**

Labelling each neighborhood by its majority pipe class gives 63 suspected lead, 10 not lead, 4 lead, and none GRR. The share of lead-or-suspected pipes is lowest downtown and along the North Side and lakefront. Elevated childhood lead rates are right-skewed, and 12 neighborhoods hold 55% of the 1,756 children with elevated BLLs. When I compared the ten highest- and lowest-BLL neighborhoods, nine of the ten high-BLL areas had 82-91% lead-or-suspected pipe shares. Several of the ten lowest-BLL areas had high pipe shares too. Location and outcome distributions already showed that a high pipe share is a factor, and is not enough by itself to explain high-BLL rates.

A correlation matrix summarized the pairwise linear associations more cleanly than a large set of separate scatterplots. Lead-or-suspected pipe share and pre-1980 housing were strongly correlated (*r* = 0.94), but each was only moderately correlated with the high-BLL rate (*r* = 0.32 and 0.34). The strongest relationships with high BLLs were prenatal care rate (*r* = -0.65), COI (*r* = -0.57), uninsured rate (*r* = 0.50), and historical high-BLL rates (*r* = 0.63). The correlation between current and historical high BLLs suggests a long-term pattern of exposure. Prenatal care was also correlated with COI (*r* = 0.70).

I also built an interactive explorer in R Shiny so the exploratory analysis was easier to use. The user selects a primary variable and sees its distribution as a histogram or boxplot, a summary table, and a map as a choropleth, hex tiles, or static pipe locations. A secondary variable adds a scatterplot and a Pearson *r*. Selecting a neighborhood highlights and labels it across views.

![R Shiny EDA explorer](report_figures/X4_shiny_eda_explorer.png)

The initial maps showed that lead or suspected lead pipes are common across much of the city, with lower shares downtown and along the North Side and lakefront. Elevated childhood lead was not singularly correlated with those pipes. It tracked prenatal care and COI more closely, and clinic access was uneven relative to where elevated rates cluster. That is why the explanatory figures examine pipe inventory against childhood lead and clinic burden, how prenatal care sorts BLLs and where areas sit above or below that prediction, which neighborhoods stand out beyond chance, how the highest- and lowest-BLL areas differ across several variables, and where low COI and high pipe share overlap.

### **Visualization design:**

The seven figures below are the explanatory visualizations from the final report. Each point or map tile represents a neighborhood, and the figures and statistics were done in R. I used position-based charts when the claim was quantitative magnitude or residual size, maps when the claim was where those patterns sit in the city, and a Bertin matrix when the claim was a multi-variable profile across extreme areas. Those forms go beyond a single summary table or one choropleth by encoding several related variables in one view, and by linking panels that share a scale or legend.

## **Results**

### **Figure A. Elevated counts and clinic access:**

Figure A is a horizontal bar chart of the 12 neighborhoods with the highest elevated-BLL counts, colored by clinic access rate. Position along a common scale is the most accurate way to compare a handful of counts, and sorting by count makes the ranking easy to see.

| Encoding | Variable |
|---|---|
| Vertical position | Neighborhood, the top 12 highest counts of high BLLs, sorted by count |
| Bar length | Number of children with an elevated BLL, 2023-2025 |
| Fill color | WIC + FQHCs per 10,000 residents: sequential single-hue purple, light for low access and dark for high access |

Raw clinic counts favor more populated areas, so I used an access rate per 10,000 residents. An earlier version used per 1,000 residents, which collapsed the legend to repeated one-decimal values. An earlier in-plot legend covered some bars, and a legend beneath the plot used too much vertical space, so the final figure keeps a vertical legend on the right.

![Figure A](report_figures/A_elevated_counts_clinic_access.png)

These 12 areas hold 54.8% of the city's 1,756 children with high BLLs. West Ridge (148) and Austin (118) alone hold 15%. Clinic access varies widely among these neighborhoods: Englewood has 3.45 sites per 10,000 residents and North Lawndale 2.06, while West Ridge has 0.77, Austin 0.82, New City 0.75, West Englewood 0.71, and South Shore 0.58. The citywide population-weighted average is about 0.82. Clinic presence alone does not capture wait times, provider availability, or travel distance. Clinic access is slightly correlated with high BLLs (*r* = 0.26), which suggests clinics are sometimes, and not always, located where elevated counts are highest.

| Neighborhood | Children with high BLLs | Clinic access rate |
|---|---:|---:|
| West Ridge | 148 | 0.77 |
| Austin | 118 | 0.82 |
| South Lawndale | 92 | 1.58 |
| Humboldt Park | 77 | 1.79 |
| Englewood | 73 | 3.45 |
| West Englewood | 71 | 0.71 |
| Chicago Lawn | 71 | 1.11 |
| North Lawndale | 69 | 2.06 |
| New City | 66 | 0.75 |
| South Shore | 62 | 0.58 |
| Auburn Gresham | 61 | 0.91 |
| South Chicago | 55 | 1.82 |

### **Figure B. Pipes versus elevated childhood lead:**

Figure B is a scatterplot with a LOESS smooth. The two main variables use the strongest encodings, the axes, and color adds child opportunity.

| Encoding | Variable |
|---|---|
| X position | Percent of pipes that are lead or suspected lead |
| Y position | Percent of children with an elevated BLL |
| Point color | COI: red-yellow-green, with red for low scores and green for high scores |
| Grey line | LOESS smooth |
| Labels | Neighborhood names for extremes and counterexamples |

Red marks low COI and green marks high COI, so areas of greatest concern stand out. Across earlier versions I simplified the title and subtitle, moved the legend into the plot, and removed the LOESS confidence band because the left side of the pipe axis has too few areas for a stable band.

![Figure B](report_figures/B_pipes_vs_childhood_lead.png)

If lead pipes alone drove high BLLs, the points would rise in a tight band. They do not. Pipe share explains about 10% of the variance in high BLLs (*r* = 0.32, *p* = 0.005, *R²* = 0.10). The population-weighted correlation is 0.48. The LOESS line is near flat below 50%, peaks near 85%, and then bends down. Englewood (86% pipes, 9.5% high BLL) and West Ridge (88%, 7.6%) pair large inventories with high rates, while Mount Greenwood (90% pipes), Edison Park (90%), and Fuller Park (84%) show 0% high-BLL rates. Low-COI areas often carry both many pipes and high rates. COI correlates with high BLLs (*r* = -0.57) and with pipe share (*r* = -0.64). The 0% high-BLL areas likely reflect thin screening rather than no lead exposure. West Ridge has moderate COI (31.5) and a high lead rate, so COI is not the whole story either.

### **Figure C. Childhood lead by prenatal-care quartile:**

Figure C uses boxplots for four quartiles of first-trimester prenatal care, with jittered points colored by COI.

| Encoding | Variable |
|---|---|
| X position | Quartile of first-trimester prenatal care rate |
| Y position | Percent of children with an elevated BLL |
| Boxplot | Median, IQR, and range of areas in each quartile |
| Jittered points | One per area |
| Point color | COI, red for low scores and green for high scores |

The quartile labels make the positions easy to decode. An earlier design colored points by lead-or-suspected pipe share, which did not show a real pattern, so the final figure colors points by COI. I also simplified a wordier title and subtitle.

![Figure C](report_figures/C_lead_by_prenatal_quartile.png)

Median childhood lead falls steadily from 4.86% in the lowest prenatal-care quartile to 3.89%, 1.83%, and 0.55% in the highest (*r* = -0.65, *p* < 0.001, *R²* = 0.42). The lowest-care quartile has mostly low-COI areas (median 17), and the highest-care quartile has mostly high-COI areas (median 56). Grouping the same neighborhoods by lead-or-suspected pipe share gives medians of 1.20%, 3.08%, 2.37%, and 2.09%, which is not a steady pattern.

| Quartile | Prenatal care | Areas | Median high BLL | Median COI |
|---|---|---:|---:|---:|
| Q1, lowest care | 54.8-62.2% | 20 | 4.86% | 17.0 |
| Q2 | 62.2-67.1% | 19 | 3.89% | 18.8 |
| Q3 | 67.2-75.0% | 19 | 1.83% | 27.3 |
| Q4, highest care | 75.7-85.7% | 19 | 0.55% | 56.5 |

This pattern does not prove that prenatal care prevents high BLLs. I read it as a marker of how well a neighborhood is served and how much disadvantage it faces. Because prenatal care tracks BLLs closely, I next looked at where rates are higher or lower than that relationship alone would predict.

### **Figure D. Prenatal-care residuals:**

Figure D pairs a residual scatterplot with a diverging choropleth. I fit high-BLL rate = 13.56 - 0.159 × prenatal care rate and mapped the residual, which is the actual rate minus the predicted rate. The slope's standard error is 0.022, *R²* is 0.42, and the residual standard deviation is 1.58.

| Encoding | Variable |
|---|---|
| Scatter X | First-trimester prenatal care rate |
| Scatter Y | Percent of children with an elevated BLL |
| Scatter line and segments | Prediction from prenatal care, and residuals for each area |
| Scatter and map color | Residual value on a diverging orange-white-blue scale |
| Map region | Community area |
| Labels | Neighborhoods with the highest and lowest residuals |

Earlier versions showed only the map and did not explain the residuals. I added the scatterplot so the residual values are visible, and I added callouts for the two highest-residual neighborhoods.

![Figure D](report_figures/D_residual_map_and_explainer.png)

44 of 77 areas are within 1 percentage point of their prediction, and 13 are beyond 2 percentage points. The largest gaps above prediction are Englewood (+4.92), West Ridge (+4.75), and West Englewood (+2.72). The largest gaps below are Armour Square (-3.79), Fuller Park (-3.83), and Riverdale (-2.97). Residuals barely track pipe share (*r* = 0.13, *p* = 0.256) and do not resemble the pipe-share map. After prenatal care is included, the pipe-share coefficient is 0.012 (*p* = 0.23). Residuals depend on a linear fit, and other fits may do better. Areas with the highest residuals may need more than additional prenatal care.

| Neighborhood | Actual high BLL | Predicted high BLL | Residual |
|---|---:|---:|---:|
| Englewood | 9.54% | 4.62% | +4.92 |
| West Ridge | 7.61% | 2.86% | +4.75 |
| West Englewood | 7.06% | 4.35% | +2.72 |
| South Chicago | 6.56% | 4.10% | +2.46 |
| North Lawndale | 6.02% | 3.80% | +2.22 |
| South Lawndale | 5.26% | 3.23% | +2.03 |
| Fuller Park | 0.00% | 3.83% | -3.83 |
| Armour Square | 0.00% | 3.79% | -3.79 |
| Riverdale | 1.48% | 4.45% | -2.97 |

### **Figure E. Funnel plot:**

Figure E is a funnel plot for comparing rates across neighborhoods of different sizes. Rates from small samples tend to vary widely by chance. The limits narrow as the number of children tested grows, and an area outside the funnel differs more than chance alone would explain. The number tested is recovered as high-BLL count divided by the high-BLL rate.

| Encoding | Variable |
|---|---|
| X position | Number of children tested |
| Y position | Percent of children with an elevated BLL |
| Horizontal line | Citywide average high-BLL rate |
| Shaded bands | 95% and 99.8% limits if only chance mattered |
| Dotted lines | The same limits, widened for real variation between areas |
| Point color | Green below the citywide average, red above it |
| Labels | Areas outside the widened 95% limits |

The citywide rate among areas with usable counts is 1,756 / 54,148 = 3.24%. An initial design left 42 of 73 areas outside the 95% limits, so I used widened limits. The overdispersion factor is the mean of the 10th-to-90th percentile winsorized squared standardized residuals, about 7.19. Limits are widened by the square root of that factor, about 2.7. Areas with a 0% rate were omitted because imputing their denominators was not defensible.

![Figure E](report_figures/E_funnel_plot.png)

Against chance alone, 26 of 73 areas lie outside the 99.8% limits and 42 lie outside the 95% limits, so differences between areas are larger than sampling noise. Against the widened limits, Englewood and West Ridge sit above 99.8%, and West Town alone sits below. Those high standouts match Figure D. Denominators come from a rounded rate, so the tested counts are approximate. Low rates can reflect thin screening. Englewood and West Ridge are not the only neighborhoods that need attention, and they have the clearest signals.

| Widened class | Neighborhoods |
|---|---|
| Above 99.8% | Englewood, West Ridge |
| Above 95% | West Englewood, South Chicago, North Lawndale |
| Below 95% | West Town |

### **Figure F. Bertin matrix:**

Figure F is a Bertin matrix for the ten highest- and lowest-BLL neighborhoods.

| Encoding | Variable |
|---|---|
| Rows | 10 highest- and 10 lowest-BLL areas, with a blank separator |
| Columns | Outcome, lead sources, and community conditions |
| Bar thickness | Variable values scaled from 0 to 1 within the 20 areas shown |
| Color | Dark blue below the citywide average, orange at or above it |

Earlier versions used one color for every neighborhood, or sequential palettes for each variable. The final matrix groups related columns, colors each value by whether it is above or below the citywide average, and notes the range and citywide average beneath each column.

![Figure F](report_figures/F_bertin_matrix.png)

All ten highest-BLL areas have below-average COI. Nine of the ten lowest-BLL areas are above average. Lead sources are less consistent across the two groups. The highest-BLL areas tend to have above-average clinic access, which matches Figure A. Only 20 areas are shown. Four of the ten lowest-BLL areas have a 0% rate, which more likely reflects limited screening. Pre-1980 housing and lead-or-suspected pipe share move together (*r* = 0.94), so those columns are nearly identical.

| Variable | Top-10 mean | Bottom-10 mean | Citywide mean |
|---|---:|---:|---:|
| High-BLL rate | 6.5% | 0.2% | 2.7% |
| Lead + GRR + suspected pipes | 90.2% | 57.8% | 80.0% |
| Not-lead pipes | 9.8% | 42.2% | 20.0% |
| Pre-1980 housing | 88.1% | 63.0% | 81.1% |
| COI | 14.6 | 56.8 | 31.5 |
| Clinics per 10,000 | 1.2 | 0.6 | 0.9 |

### **Figure G. Child opportunity and pipe-share burden areas:**

Figure G is a four-class choropleth. Each community area is colored by whether its COI and lead-or-suspected pipe share are above or below the city medians, COI 26.9 and pipe share 86.05%. The legend is a 2×2 matrix of the class combinations, with counts and concern labels. An earlier version listed the combinations in a standard legend.

![Figure G](report_figures/G_opportunity_pipes_two_by_two.png)

The 26 high-concern areas, low COI and high pipe share, cluster on the south and west sides, plus a smaller northwest group. They hold 33.5% of the city population and 49.7% of children with high BLLs. All low-COI areas together hold 47.3% of the population and 75.4% of high-BLL children. COI splits the geographic groups more clearly than pipe share does. The categories depend on medians, so communities with similar conditions can fall into different groups. "Concern" here refers to neighborhood conditions, not to the outcome itself. The map shows community-level patterns and helps identify areas for further investigation.

| Class | Areas | Mean high BLL | Share of population | Share of high-BLL children |
|---|---:|---:|---:|---:|
| High COI, low pipes | 25 | 1.5% | 40.2% | 13.0% |
| High COI, high pipes | 13 | 2.0% | 12.5% | 11.6% |
| Low COI, low pipes | 13 | 3.7% | 13.7% | 25.7% |
| Low COI, high pipes | 26 | 3.6% | 33.5% | 49.7% |
| All low-COI areas | 39 | 3.6% | 47.3% | 75.4% |

## **Additional results**

Pearson correlations across all 77 neighborhoods:

| Pair | *r* | *p* | *R²* |
|---|---:|---:|---:|
| High BLL and lead-or-suspected pipe share | 0.32 | 0.005 | 0.10 |
| High BLL and lead + GRR + suspected share | 0.35 | 0.002 | 0.12 |
| High BLL and pre-1980 housing | 0.34 | 0.002 | 0.12 |
| High BLL and prenatal care | -0.65 | 1.86e-10 | 0.42 |
| High BLL and COI | -0.57 | 6.65e-08 | 0.32 |
| High BLL and uninsured rate | 0.50 | 2.86e-06 | 0.25 |
| High BLL and clinics per 10,000 | 0.26 | 0.021 | 0.07 |
| High BLL and historical BLL ≥ 10 | 0.63 | 9.73e-10 | 0.39 |
| Pipe share and pre-1980 housing | 0.94 | 6.31e-37 | 0.88 |
| Pipe share and COI | -0.64 | 4.05e-10 | 0.41 |
| Prenatal care and COI | 0.70 | 1.76e-12 | 0.49 |
| Pipe share and residual after prenatal care | 0.13 | 0.256 | 0.02 |
| Partial: pipe share and high BLL, given prenatal care | 0.14 | 0.227 | 0.02 |
| Partial: pipe share and high BLL, given prenatal care and COI | 0.01 | 0.898 | 0.00 |

Additional checks: Spearman correlations were 0.22 for high BLL and pipe share, -0.65 for prenatal care, -0.58 for COI, and 0.36 for clinics per 10,000. Neighborhoods with a WIC office had a mean high-BLL rate of 4.0%, compared with 1.8% in neighborhoods without one (Wilcoxon *p* = 0.002). 62% of children with elevated BLLs live in areas with a WIC office.

A few neighborhood figures used in the report:

| Neighborhood | Notes |
|---|---|
| West Ridge | Population 78,390; pipe share 88.3%; high-BLL rate 7.6%; COI 31.5; 148 children with elevated BLLs |
| Englewood | Population 23,161; prenatal care 56.1%; COI 5.6; pipe share 86.05%; high-BLL rate 9.5% |
| Fuller Park | Population 2,341; high-BLL rate 0%; pipe share 84.4%; COI 10.3 |
| Mount Greenwood | Pipe share 90.2%; high-BLL rate 0%; prenatal care 83.8% |
| Edison Park | Pipe share 89.7%; high-BLL rate 0%; prenatal care 85.7% |
| Oakland | Population 6,940; pipe share 26.7%; high-BLL rate 3.8% |

Earlier drafts that did not make the final set included paired choropleths of pipe share and childhood BLL, a prenatal-care dot plot for the highest and lowest BLL neighborhoods, a choropleth of lead and unknown service-line counts with clinic locations, a scatterplot of clinic volume against pipe volume, a COI and pipe-share map with high-BLL glyphs, and Bertin matrices for all neighborhoods sorted by rate and by similarity. Those drafts helped settle the final encodings. A point map of every service line was also too dense to show neighborhood counts, so the main figures group pipes by community area.

## **Discussion**

The pipe inventory across the city is large and does not by itself sort children's blood lead rates. Prenatal care and COI sort those rates much better. Even after prenatal care is taken into account, a handful of areas, led by Englewood and West Ridge, stay well above the prediction. Areas differ far more than random chance allows, and Englewood and West Ridge remain the clearest standouts even against the widened funnel limits. The high-BLL and low-BLL groups differ most on COI. The south and west sides, plus a smaller northwest group, have the most overlap of low opportunity and large pipe inventories. Clinic access is uneven relative to the number of elevated tests, including neighborhoods in those high-concern areas.

The position-based charts carry the quantitative argument, the maps carry the geography, and the matrix carries the multi-variable profile. Each figure shows something the others do not.

Interventions aimed only at the pipe inventory would cover most of the city, so they cannot by themselves prioritize neighborhoods. The 26 high-concern areas hold about 34% of the population and 50% of elevated-BLL children. The four areas with a 0% rate, and any area with thin testing, need closer investigation before they can be treated as safe. Areas in the lowest prenatal-care quartile have a median childhood lead rate of 4.9%, compared with 0.5% in the highest quartile. Several areas with many elevated BLLs, including West Ridge, Austin, New City, West Englewood, and South Shore, have clinic access at or below the citywide rate. Englewood and West Ridge stay well above the elevated-BLL prediction even after prenatal care, so they likely need further investigation into housing, paint, and testing practices before an intervention is chosen. Prenatal care and COI are themselves tied to social conditions, lead rates depend on screening, and these data are limited to the neighborhood level.

Further analysis suggested by the figures includes a predictive model with several features and attention to multicollinearity, since pipe share and pre-1980 housing should not be used together. Other useful checks are the uninsured rate, crowded housing, and the historical high-BLL rate; a spatial test of the residuals, such as Moran's I; small-area smoothing of the high-BLL rates; and a check of how the burden-area classes change if the splits use terciles instead of medians.

With more time, census tracts would show detail that the larger community areas hide. The actual number of children tested should replace the recovered denominators. A multi-year series would show change over time, and water-sample data would show the magnitude of lead exposure risk.

Overall, the project shows the value of combining environmental, healthcare, and demographic data to understand childhood lead exposure across Chicago. Lead infrastructure remains a widespread concern, and the findings suggest that public health planning needs a broader approach that also considers healthcare access, child opportunity, and neighborhood conditions. Those findings can guide further investigation and help identify communities that may benefit from additional resources and support.

## **What I learned**

I have worked as a data scientist for a few years and have a bachelor's in data science, so my usual instinct is to move quickly into statistical analysis and modeling, with some exploratory analysis beforehand. This project taught me that careful visualization can deepen an understanding of the data beyond what a correlation or a model reports on its own. Choices about mappings, encodings, scales, units of analysis, and color force a closer look at the variables. At the other end of a project, a polished explanatory figure is often the only way a non-technical audience will see the result. I work mostly with non-technical colleagues, so that skill already matters in my day-to-day work.

## **References**

City of Chicago & Illinois Environmental Protection Agency. (2025). Lead service line inventory (April 2025 submission) [Data set]. Inside Climate News, WBEZ, & Chicago Sun-Times. https://github.com/InsideClimateNews/2025-08-chicago-lead-service-lines

Chicago Department of Public Health. (n.d.). Chicago Health Atlas [Data set]. https://chicagohealthatlas.org/download

City of Chicago. (n.d.). Boundaries - Community Areas (current) [Data set]. Chicago Data Portal. https://data.cityofchicago.org/Facilities-Geographic-Boundaries/Boundaries-Community-Areas-current-/cauq-8yn6

Agency for Toxic Substances and Disease Registry. (n.d.). Environmental Justice Index (EJI) [Data set]. U.S. Department of Health and Human Services. https://www.atsdr.cdc.gov/place-health/php/eji/index.html

Ruckart, P. Z., Jones, R. L., Courtney, J. G., LeBlanc, T. T., Jackson, W., Karwowski, M. P., Cheng, P.-Y., Allwood, P., Svendsen, E. R., & Breysse, P. N. (2021). Update of the blood lead reference value — United States, 2021. *Morbidity and Mortality Weekly Report, 70*(43), 1509-1512. https://www.cdc.gov/mmwr/volumes/70/wr/mm7043a4.htm

Halmo, L., & Nappe, T. M. (2023). Lead toxicity. In *StatPearls*. StatPearls Publishing. https://www.ncbi.nlm.nih.gov/books/NBK541097/

Centers for Disease Control and Prevention. (2021). CDC updates blood lead reference value to 3.5 µg/dL. https://www.cdc.gov/lead-prevention/php/news-features/updates-blood-lead-reference-value.html

Centers for Disease Control and Prevention. (n.d.). Lead exposure symptoms and complications. https://www.cdc.gov/lead-prevention/symptoms-complications/

Mayo Clinic Staff. (2025, December 24). Lead poisoning: Symptoms and causes. Mayo Clinic. https://www.mayoclinic.org/diseases-conditions/lead-poisoning/symptoms-causes/syc-20354717

World Health Organization. (n.d.). Lead poisoning. https://www.who.int/news-room/fact-sheets/detail/lead-poisoning-and-health

Ramirez-Franco, J., Aldhous, P., Gopal, K., Aldern, C., & Qin, A. (2025, August 28). How we mapped Chicago's lead pipe problem and what we learned. Inside Climate News. https://insideclimatenews.org/news/28082025/how-we-mapped-chicago-lead-pipe-problem/

Gopal, K., & Ramirez-Franco, J. (2025, June 26). Chicago's plan to replace lead pipes puts it 30 years behind the federal deadline. Inside Climate News. https://insideclimatenews.org/news/26062025/chicago-lead-pipe-replacement-plan/

Environmental Protection Agency. (n.d.). Frequent questions about general information about lead. https://www.epa.gov/lead/frequent-questions-general-information-about-lead
