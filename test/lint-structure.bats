setup() { REPO="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"; LINT="$REPO/.taskfiles/scripts/lint-structure.sh"; }

@test "valid fixture passes" {
  run "$LINT" --module "$BATS_TEST_DIRNAME/fixtures/valid"
  [ "$status" -eq 0 ]
}
@test "missing description fails" {
  run "$LINT" --module "$BATS_TEST_DIRNAME/fixtures/missing-desc"
  [ "$status" -ne 0 ]
  [[ "$output" == *"description"* ]]
}
@test "explicit skill without wrapper fails" {
  run "$LINT" --module "$BATS_TEST_DIRNAME/fixtures/explicit-no-wrapper"
  [ "$status" -ne 0 ]
  [[ "$output" == *"command wrapper"* ]]
}
@test "the real module passes" {
  run "$LINT" --module "$REPO"
  [ "$status" -eq 0 ]
}
