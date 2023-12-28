module Main where

import Tests (runAllParserTests, runAllAssemblerTests)

main :: IO ()
main = do
    putStrLn "Running Assembler Tests:"
    runAllAssemblerTests
    putStrLn "Running Parser Tests:"
    runAllParserTests
