It is best to use it in conjunction with [Git for Windows](https://gitforwindows.org/), for example.

```
PS C:\> echo "100 200 300 400" | teip -f 3 -- 'C:\Program Files\Git\usr\bin\sed.exe' 's/./@/g'
100 200 @@@ 400
```

If `C:\Program Files\Git\usr\bin` is included in the `Path`, the below command will work as well.

```
PS C:\> echo "100 200 300 400" | teip -f 3 -- sed 's/./@/g'
100 200 @@@ 400
```
