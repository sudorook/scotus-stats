#!/usr/bin/env Rscript

# SPDX-FileCopyrightText: 2024 sudorook <daemon@nullcodon.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This program is free software: you can redistribute it and/or modify it
# under the terms of the GNU General Public License as published by the Free
# Software Foundation, either version 3 of the License, or (at your option)
# any later version.
#
# This program is distributed in the hope that it will be useful, but
# WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
# or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License
# for more details.
#
# You should have received a copy of the GNU General Public License along
# with this program. If not, see <https://www.gnu.org/licenses/>.

# Loads the U.S. Supreme Court Justices Database and builds the tables that
# stats.Rmd plots:
#
#   stints       one row per continuous period of service
#   people       one row per justice, with background traits
#   court_years  one row per sitting justice on December 31 of each year

library(tidyverse)

# Read everything as text: codes such as "888. never married" are mixed in with
# plain values.
nominations <- read_csv(
  "justicesdata2022.csv",
  col_types = cols(.default = col_character())
)

# Entries look like "3. died in office".
code <- function(x) as.integer(str_extract(x, "^\\d+"))
label <- function(x) str_remove(x, "^\\d+\\.\\s*")

# Codes such as "999. UNCLEAR" become NA.
parse_date <- function(x) as.Date(x, format = "%m/%d/%Y")

years_between <- function(from, to) as.numeric(to - from) / 365.25

# Everyone who served, including under a recess appointment.
service <- nominations |>
  filter(code(success) != 0) |>
  mutate(
    # The database has Breyer leaving on 06/03/2022; he retired on 06/30/2022.
    datesere = if_else(
      name == "Breyer, Stephen G." & datesere == "06/03/2022",
      "06/30/2022", datesere
    ),
    birth = coalesce(
      parse_date(birdate),
      as.Date(paste0(biryear, "-07-01")) # three justices: only the year is known
    )
  )

# A justice has separate rows for a recess appointment, the confirmed
# appointment and a promotion to chief justice. spaethid is shared across those,
# but differs for the two who left and came back (Rutledge and Hughes).
stints <- service |>
  summarise(
    birth = first(birth),
    start = min(parse_date(dateserb), na.rm = TRUE),
    end = last(parse_date(datesere)),
    age_start = as.integer(first(agenom)),
    age_end = suppressWarnings(as.integer(last(agedep))),
    reason_code = code(last(reasdep)),
    reason = label(last(reasdep)),
    next_position = label(last(postdep)),
    .by = c(name, spaethid)
  ) |>
  mutate(
    tenure = years_between(start, end),
    reason_group = recode_values(
      reason_code,
      3 ~ "Died in office",
      c(1, 2, 6) ~ "Age or health",
      c(8, 10) ~ "Another position or candidacy",
      c(4, 7, 9, 11) ~ "Other",
      12 ~ "Recess appointment not confirmed"
    )
  )

ivy_codes <- c(
  11, # Brown
  24, # Columbia
  25, # Cornell
  31, # Dartmouth
  47, # Harvard
  84, # Pennsylvania
  85, # Princeton
  117 # Yale
)

people <- service |>
  slice_head(n = 1, by = name) |>
  transmute(
    name,
    ivy = code(undsch) %in% ivy_codes | code(lawsch) %in% ivy_codes |
      code(gradsch) %in% ivy_codes,
    law_school = factor(
      recode_values(code(lawsta), 2 ~ "Graduated", 1 ~ "Attended", 888 ~ "None"),
      levels = c("Graduated", "Attended", "None")
    ),
    family_status = factor(
      str_to_sentence(label(famses)),
      levels = c("Upper", "Upper-middle", "Middle", "Lower-middle", "Lower")
    ),
    judicial_family = code(famjud) == 1,
    religion = factor(
      recode_values(
        code(nomrelig),
        6 ~ "Episcopalian",
        10 ~ "Presbyterian",
        13 ~ "Roman Catholic",
        7 ~ "Jewish",
        14 ~ "Unitarian",
        default = "Other Protestant"
      ),
      levels = c(
        "Episcopalian", "Presbyterian", "Other Protestant", "Unitarian",
        "Roman Catholic", "Jewish"
      )
    ),
    military = code(militbr) != 888,
    # 888 is "never married", 999 is unknown.
    children = recode_values(code(child), 888 ~ 0L, 999 ~ NA, default = code(child)),
    birth_state = label(birthst),
    childhood_state = label(childst)
  )

# The database ends in October 2022, and the court did not change again that year.
court_years <- tibble(year = 1790:2022) |>
  mutate(date = as.Date(paste0(year, "-12-31"))) |>
  inner_join(stints, join_by(date >= start)) |>
  filter(is.na(end) | end > date) |>
  mutate(age = years_between(birth, date), served = years_between(start, date)) |>
  select(year, name, age, served) |>
  left_join(people, join_by(name))

# Stop the report if the tables stop matching the database.
local({
  final <- stints |> slice_max(start, by = name) |> filter(!is.na(end))
  size <- count(court_years, year)
  now <- filter(court_years, year == 2022)
  stopifnot(
    nrow(stints) == 118, sum(!is.na(stints$end)) == 109,
    nrow(people) == 116, nrow(final) == 107, sum(final$reason_code == 3) == 51,
    !anyNA(select(people, -children)), sum(is.na(people$children)) == 2,
    !anyNA(stints$reason_group[!is.na(stints$end)]),
    all(between(size$n, 5, 10)), identical(size$year[size$n == 10], 1863:1864),
    !anyDuplicated(select(court_years, year, name)),
    sum(people$ivy) == 61, sum(people$law_school != "None") == 72,
    sum(people$judicial_family) == 26, sum(people$military) == 39,
    nrow(now) == 9, sum(now$ivy) == 8,
    round(mean(now$age), 1) == 62.5, round(median(now$age), 1) == 62.7
  )
})
