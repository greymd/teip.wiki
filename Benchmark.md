# Precondition for benchmark

## Environment

* Platform: AWS t3.medium (vCPU x 2, Memory 4 GiB)

* Storage: EBS volume gp2 / 200 GiB (600 IOPS)

~~~~~
$ cat /etc/issue
Ubuntu 18.04.1 LTS \n \l

$ uname -r -v -m -o
5.3.0-1019-aws #21~18.04.1-Ubuntu SMP Mon May 11 12:33:03 UTC 2020 x86_64 GNU/Linux
~~~~~

~~~~~
$ sed --version
sed (GNU sed) 4.4
~~~~~

~~~~~
$ awk --version
GNU Awk 4.1.4, API: 1.1 (GNU MPFR 4.0.1, GNU MP 6.1.2)
~~~~~

~~~~~
$ zsh --version
zsh 5.4.2 (x86_64-ubuntu-linux-gnu)
~~~~~

`teip` built by `cargo build --release --target x86_64-unknown-linux-musl`.

~~~~~
$ teip --version
teip: 1.0.0

$ ldd $(which teip)
        not a dynamic executable
~~~~~


## File to be processed

* Dummy `/var/log/secure`
  - https://github.com/greymd/test_files/blob/master/logs/test_secure.gz
* Approx 100 MiB (104857674 bytes)
* 1,078,333 lines
* Includes 761,231 IP addresses
* Extracted before benchmarking

~~~~~
$ wc test_secure
  1078333  13068857 104857674 test_secure

$ cat test_secure
May 26 03:19:26 localhost sshd[17872]: Received disconnect from 192.0.2.152 port 29864:11:  [preauth]
May 26 03:19:26 localhost sshd[17872]: Disconnected from 192.0.2.78 port 29864 [preauth]
May 26 03:21:10 localhost sshd[17927]: Invalid user amavis1 from 192.0.2.148 port 53364
May 26 03:21:10 localhost sshd[17927]: input_userauth_request: invalid user amavis1 [preauth]
May 26 03:21:10 localhost sshd[17927]: Received disconnect from 192.0.2.189 port 53364:11: Bye Bye [preauth]
...

$ grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' test_secure | wc -l
761231
~~~~~

## How benchmarking

Measuring the time to take all IP addresses in the file to be masked.

* Replace all the IP address in the file with `@@@.@@@.@@@.@@@`, like this.

~~~~~
May 26 03:19:26 localhost sshd[17872]: Received disconnect from @@@.@@@.@@@.@@@ port 29864:11:  [preauth]
May 26 03:19:26 localhost sshd[17872]: Disconnected from @@@.@@@.@@@.@@@ port 29864 [preauth]
...
~~~~~

* Print the result to `/dev/null` during the benchmark
* Clear the page cache before hand.
* The regular expression `([0-9]{1,3}\.){3}[0-9]{1,3}` is used to match the IP address
* Input is given by the redirection `< test_secure` on Zsh
* `time` and `pv` commands are used to measure the actual processing time
* Try three times and calculate the average
* Here are the cases for benchmarking

* (1) awk(gsub)

```
$ awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' < test_secure
```

* (2) sed(s//)

```
$ sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure
```

* (3) teip + awk(gsub)
```
$ teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' < test_secure
```

* (4) teip + sed(s//)
```
$ teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure
```

But they may be unfair benchmarks for `teip`.
Because the last two cases use the same regular expression twice.
Try the following two cases which uses the regular expression only once per execution.
The target commands are just printing `@@@.@@@.@@@.@@@`.

* (5) teip + sed(i text)
```
$ teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{print "@@@.@@@.@@@.@@@"}' < test_secure
```

* (6) teip + awk(only print)
```
$ teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -n 'i@@@.@@@.@@@.@@@' < test_secure
```

* Check that all the results are same before the benchmark
```
$ awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' < test_secure > by_awk
$ sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure > by_sed
$ teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' < test_secure > by_teip_awk
$ teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure > by_teip_sed
$ teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{print "@@@.@@@.@@@.@@@"}' < test_secure > by_teip_awk2
$ teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -n 'i@@@.@@@.@@@.@@@' < test_secure > by_teip_sed2
$ md5sum by_*
f6a06ada3478e650a01731325f262508  by_awk
f6a06ada3478e650a01731325f262508  by_sed
f6a06ada3478e650a01731325f262508  by_teip_awk
f6a06ada3478e650a01731325f262508  by_teip_awk2
f6a06ada3478e650a01731325f262508  by_teip_sed
f6a06ada3478e650a01731325f262508  by_teip_sed2
```

* As of v1.0.0, `-r` option is used for selecting by regular expression. This is corresponding to `-og` option in v1.2.0.

## Benchmark result

<!--
$ cat tmp | grep -e total -e '^#' | grep -v '^pv' | sed -E 's/.*([^0-9.][0-9.]+ total)/\1/' | sed 's/^#* //;s/ total//' | paste - - - - | awk -F'\t' '{OFS="\t"; m=($2+$3+$4)/3; printf("|%s|%2.3f", $0, m);printf("|%2.3f|\n", (104857674/2^20)/m);}' | tr '\t' '|'
-->

| case                   | 1st(sec) | 2nd(sec) | 3rd(sec) | mean(sec) | MiB/sec |
|------------------------|----------|----------|----------|-----------|---------|
| awk(gsub)              | 8.244    | 8.132    | 8.289    | 8.222     | 12.163  |
| sed(s//)               | 5.675    | 5.452    | 5.439    | 5.522     | 18.109  |
| teip + awk(gsub)       | 4.336    | 4.552    | 4.177    | 4.355     | 22.962  |
| teip + sed(s//)        | 3.349    | 3.497    | 3.273    | 3.373     | 29.647  |
| teip + awk(only print) | 2.093    | 1.767    | 2.021    | 1.960     | 51.012  |
| teip + sed(i text)     | 1.772    | 1.680    | 1.662    | 1.705     | 58.663  |

* The mean value rounded to the third decimal place.
* MiB/s ... 104857674 / 2^20 / mean

Here are details.

### awk(gsub)

```
$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' test_secure | pv >/dev/null
 103MiB 0:00:08 [12.5MiB/s] [                  <=>                                                                                    ]
awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}'   7.81s user 0.15s system 96% cpu 8.244 total
pv > /dev/null  0.04s user 0.16s system 2% cpu 8.244 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' test_secure | pv >/dev/null
 103MiB 0:00:08 [12.7MiB/s] [                  <=>                                                                                    ]
awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}'   7.91s user 0.19s system 99% cpu 8.132 total
pv > /dev/null  0.09s user 0.25s system 4% cpu 8.132 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' test_secure | pv >/dev/null
 103MiB 0:00:08 [12.5MiB/s] [                  <=>                                                                                    ]
awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}'   8.05s user 0.20s system 99% cpu 8.289 total
pv > /dev/null  0.04s user 0.30s system 4% cpu 8.289 total
```


## sed(s//)

```
$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure | pv > /dev/null
 103MiB 0:00:05 [18.2MiB/s] [            <=>                                                                                          ]
sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure  5.35s user 0.23s system 98% cpu 5.675 total
pv > /dev/null  0.00s user 0.31s system 5% cpu 5.674 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure | pv > /dev/null
 103MiB 0:00:05 [18.9MiB/s] [            <=>                                                                                          ]
sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure  5.27s user 0.16s system 99% cpu 5.452 total
pv > /dev/null  0.06s user 0.39s system 8% cpu 5.450 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure | pv > /dev/null
 103MiB 0:00:05 [19.0MiB/s] [            <=>                                                                                          ]
sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure  5.25s user 0.17s system 99% cpu 5.439 total
pv > /dev/null  0.09s user 0.25s system 6% cpu 5.437 total
```

### teip + awk(gsub)

```
$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' < test_secure | pv > /dev/null
 103MiB 0:00:04 [23.8MiB/s] [          <=>                                                                                            ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk  < test_secure  2.97s user 0.16s system 72% cpu 4.336 total
pv > /dev/null  0.02s user 0.09s system 2% cpu 4.336 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' < test_secure | pv > /dev/null
 103MiB 0:00:04 [22.7MiB/s] [          <=>                                                                                            ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk  < test_secure  3.24s user 0.16s system 74% cpu 4.552 total
pv > /dev/null  0.02s user 0.07s system 1% cpu 4.551 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{gsub("([0-9]{1,3}\\.){3}[0-9]{1,3}","@@@.@@@.@@@.@@@",$0);print}' < test_secure | pv > /dev/null
 103MiB 0:00:04 [24.7MiB/s] [          <=>                                                                                            ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk  < test_secure  3.01s user 0.17s system 76% cpu 4.177 total
pv > /dev/null  0.01s user 0.07s system 1% cpu 4.176 total
```

### teip + sed(s//)

```
$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure | pv > /dev/null
 103MiB 0:00:03 [30.9MiB/s] [        <=>                                                                                              ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -r  < test_secure  2.83s user 0.18s system 89% cpu 3.349 total
pv > /dev/null  0.03s user 0.08s system 3% cpu 3.348 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure | pv > /dev/null
 103MiB 0:00:03 [29.6MiB/s] [        <=>                                                                                              ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -r  < test_secure  3.17s user 0.17s system 95% cpu 3.497 total
pv > /dev/null  0.01s user 0.09s system 2% cpu 3.496 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -r 's/([0-9]{1,3}\.){3}[0-9]{1,3}/@@@.@@@.@@@.@@@/g' < test_secure | pv > /dev/null
 103MiB 0:00:03 [31.6MiB/s] [        <=>                                                                                              ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -r  < test_secure  2.91s user 0.19s system 94% cpu 3.273 total
pv > /dev/null  0.02s user 0.08s system 3% cpu 3.273 total
```

### teip + awk(only print)

```
$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{print "@@@.@@@.@@@.@@@"}' < test_secure | pv > /dev/null
 103MiB 0:00:02 [49.4MiB/s] [      <=>                                                                                                ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{print "@@@.@@@.@@@.@@@"}' <   2.83s user 0.22s system 145% cpu 2.093 total
pv > /dev/null  0.02s user 0.10s system 5% cpu 2.093 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{print "@@@.@@@.@@@.@@@"}' < test_secure | pv > /dev/null
 103MiB 0:00:01 [58.5MiB/s] [    <=>                                                                                                  ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{print "@@@.@@@.@@@.@@@"}' <   2.43s user 0.21s system 149% cpu 1.767 total
pv > /dev/null  0.02s user 0.09s system 6% cpu 1.766 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{print "@@@.@@@.@@@.@@@"}' < test_secure | pv > /dev/null
 103MiB 0:00:02 [51.2MiB/s] [      <=>                                                                                                ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- awk '{print "@@@.@@@.@@@.@@@"}' <   2.83s user 0.19s system 149% cpu 2.021 total
pv > /dev/null  0.03s user 0.07s system 4% cpu 2.021 total
```

### teip + sed(i text)

```
$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -n 'i@@@.@@@.@@@.@@@' < test_secure | pv > /dev/null
 103MiB 0:00:01 [58.4MiB/s] [    <=>                                                                                                           ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -n 'i@@@.@@@.@@@.@@@' <   2.41s user 0.18s system 146% cpu 1.772 total
pv > /dev/null  0.03s user 0.08s system 5% cpu 1.772 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -n 'i@@@.@@@.@@@.@@@' < test_secure | pv > /dev/null
 103MiB 0:00:01 [61.6MiB/s] [    <=>                                                                                                           ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -n 'i@@@.@@@.@@@.@@@' <   2.31s user 0.20s system 149% cpu 1.680 total
pv > /dev/null  0.03s user 0.07s system 6% cpu 1.679 total

$ sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
$ time teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -n 'i@@@.@@@.@@@.@@@' < test_secure | pv > /dev/null
 103MiB 0:00:01 [62.3MiB/s] [    <=>                                                                                                           ]
teip -r '([0-9]{1,3}\.){3}[0-9]{1,3}' -- sed -n 'i@@@.@@@.@@@.@@@' <   2.37s user 0.14s system 151% cpu 1.662 total
pv > /dev/null  0.01s user 0.09s system 5% cpu 1.661 total
```