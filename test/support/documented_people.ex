defmodule EctoCooler.DocumentedPeople do
  # Compiled by Mix because modules defined in test files carry no docs.
  use EctoCooler

  using_repo EctoCooler.TestRepo do
    resource(EctoCooler.TestSchema.Person, suffix: true)
  end
end
