library(rvest)
library(dplyr)

url <- "https://www.nirfindia.org/Rankings/2025/OverallRanking.html"
page <- read_html(url)

td_nodes <- page %>% html_elements("td") %>% html_text(trim = TRUE)
length(td_nodes)
n=length(td_nodes)/11  
n

# Initialize data frame
nirf_df <- data.frame(
  ID = character(),
  Name = character(),
  TLR = numeric(),
  RPC = numeric(),
  GO = numeric(),
  OI = numeric(),
  Perception = numeric(),
  City = character(),
  State = character(),
  Score = numeric(),
  Rank = integer(),
  stringsAsFactors = FALSE
)

#Function for extracting college name
clean_name <- function(raw_text) {
  first_line <- strsplit(raw_text, "\\r?\\n")[[1]][1]
  first_part <- sub("More Details.*", "", first_line)
  clean <- trimws(first_part)
  return(clean)
}

# Loop over each 11-row chunk
for (i in 1:n) 
{
  start <- (i - 1) * 11 + 1
  chunk <- td_nodes[start:(start + 10)]
  
  nirf_df[i, ] <- list(
    ID         = chunk[1],
    Name       = clean_name(chunk[2]),         
    TLR        = as.numeric(chunk[3]),
    RPC        = as.numeric(chunk[4]),
    GO         = as.numeric(chunk[5]),
    OI         = as.numeric(chunk[6]),
    Perception = as.numeric(chunk[7]),
    City       = chunk[8],
    State      = chunk[9],
    Score      = as.numeric(chunk[10]),
    Rank       = as.integer(chunk[11])
  )
}

# Preview scraped data
print(head(nirf_df))
write.csv(nirf_df,file="2025_overall.csv",row.names = FALSE)
