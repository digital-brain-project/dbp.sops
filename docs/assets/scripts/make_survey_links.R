# Generate personalised Qualtrics screening links for DBP participants
#
# Each participant gets a unique token of the form  SITE-XXXXXXXX
# (e.g. GVA-7KQ2M9TX). The site prefix guarantees that two sites can never
# produce the same token, even if they run this script independently.
#
# Input : emails.csv      -> one row per participant, with a column `email`
# Output: id_table.csv    -> email, token, link
#
# !! id_table.csv links emails to tokens: it is identifying data.
# !! Keep it on secure site storage and NEVER commit it to GitHub.

library(tidyverse)

# ---- Settings to edit ------------------------------------------------------
site_code <- "GVA"   # your site's code (see Naming conventions); 2-4 capital letters
base_url  <- "https://fpse.qualtrics.com/jfe/form/SV_b8aPATNcVDmwQgS"  # your survey link
input_file  <- "emails.csv"
output_file <- "id_table.csv"
# ---------------------------------------------------------------------------

stopifnot(str_detect(site_code, "^[A-Z]{2,4}$"))

participants <- read_csv(input_file, show_col_types = FALSE) |>
  mutate(email = str_to_lower(str_trim(email))) |>
  distinct(email)

# Re-use tokens already issued, so a participant always keeps the same token
# when new people are added to emails.csv (order of rows doesn't matter).
if (file.exists(output_file)) {
  existing <- read_csv(output_file, show_col_types = FALSE)
} else {
  existing <- tibble(email = character(), token = character(), link = character())
}

new_people <- anti_join(participants, existing, by = "email")

# Random 8-character code, without ambiguous characters (0/O, 1/I)
alphabet  <- c(LETTERS[!LETTERS %in% c("O", "I")], 2:9)
make_code <- function() paste(sample(alphabet, 8, replace = TRUE), collapse = "")

codes <- character(0)
while (length(codes) < nrow(new_people)) {
  candidate <- str_c(site_code, "-", make_code())
  if (!candidate %in% c(existing$token, codes)) codes <- c(codes, candidate)
}

id_table <- bind_rows(
  existing,
  new_people |>
    mutate(token = codes,
           link  = str_c(base_url, "?token=", token))
)

write_csv(id_table, output_file)
message(nrow(new_people), " new token(s) created; ", nrow(id_table), " in total.")
