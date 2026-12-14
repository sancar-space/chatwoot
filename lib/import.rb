module Import
  # SQL fragment to filter messages that were imported (not received live).
  # Used to exclude imported rows from coverage watermark calculations.
  IMPORTED_SQL = Arel.sql("content_attributes->>'imported' = 'true'").freeze
end
