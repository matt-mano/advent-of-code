# Running kotlin from the cli
``` bash
brew install kotlin
kotlinc first_challenge.kt -include-runtime -d first_challenge.jar && java -jar first_challenge.jar
kotlinc second_challenge.kt -include-runtime -d second_challenge.jar && java -jar second_challenge.jar
```