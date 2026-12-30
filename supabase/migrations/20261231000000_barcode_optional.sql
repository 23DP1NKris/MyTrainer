-- A product without a barcode is allowed. The check used to fail with an error
-- for a missing code; now it is skipped.
alter function public.is_valid_barcode(text) returns null on null input;
