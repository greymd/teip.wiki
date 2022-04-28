# Memory Usage Benchmark

## `-e` option

`-e` requires two to three times as much memory as the standard input as of teip v2.0.

### Prerequisites

* Host: On GitHub Actions as of 28 April 2022
* Version teip v2.0
* `/proc/meminfo`

```
MemTotal:        7113128 kB
MemFree:         3749432 kB
MemAvailable:    6252168 kB
Buffers:          203428 kB
```

### Result

```
$ du -hs
501M	test_secure
$ valgrind --tool=massif --time-unit=ms --massif-out-file=mem_usage_half.txt ./target/release/teip -e 'awk "NR % 2 == 0 {print NR}"' -- sed 's/./@/g' < test_secure > /dev/null
$ ms_print ./mem_usage_half.txt | awk 'NR==1,/Detailed snapshots/{print}'
--------------------------------------------------------------------------------
Command:            ./target/release/teip -e awk "NR % 2 == 0 {print NR}" -- sed s/./@/g
Massif arguments:   --time-unit=ms --massif-out-file=mem_usage_half.txt
ms_print arguments: ./mem_usage_half.txt
--------------------------------------------------------------------------------


    GB
1.580^                   #                                                    
     |                  :#::                                                  
     |                 @:#:::::                                               
     |                @@:#::::::::                                            
     |                @@:#::::::::::@                                         
     |               @@@:#::::::::::@:::                                      
     |              @@@@:#::::::::::@: ::::                                   
     |            @@@@@@:#::::::::::@: :::                                    
     |           @@ @@@@:#::::::::::@: ::: :                                  
     |           @@ @@@@:#::::::::::@: ::: :::                                
     |          @@@ @@@@:#::::::::::@: ::: :: :::::                           
     |          @@@ @@@@:#::::::::::@: ::: :: :: ::::::                       
     |        @@@@@ @@@@:#::::::::::@: ::: :: :: :::::::::@:                  
     |        @ @@@ @@@@:#::::::::::@: ::: :: :: :::::::::@::::@:             
     |      :@@ @@@ @@@@:#::::::::::@: ::: :: :: :::::::::@::::@::::@         
     |     @:@@ @@@ @@@@:#::::::::::@: ::: :: :: :::::::::@::::@::::@::::@    
     |    @@:@@ @@@ @@@@:#::::::::::@: ::: :: :: :::::::::@::::@::::@::::@    
     |    @@:@@ @@@ @@@@:#::::::::::@: ::: :: :: :::::::::@::::@::::@::::@:   
     |   :@@:@@ @@@ @@@@:#::::::::::@: ::: :: :: :::::::::@::::@::::@::::@::  
     | @@:@@:@@ @@@ @@@@:#::::::::::@: ::: :: :: :::::::::@::::@::::@::::@::: 
   0 +----------------------------------------------------------------------->s
     0                                                                   173.8

```