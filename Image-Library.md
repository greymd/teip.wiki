### Logo
![png image](https://raw.githubusercontent.com/wiki/greymd/teip/img/logo.png)

### Small image for Windows installer
![small image for Windows installer](https://user-images.githubusercontent.com/3874767/164158625-3ca98843-b38a-4c44-b815-03781402c6a8.png)
```
convert -size 110x106 canvas: PNG32:white.png
convert logo.png -resize "90^>" small_logo.png
composite -gravity center -compose over small_logo.png white.png wizard.png
```

### Long image for Windows installer
![wizard_long](https://user-images.githubusercontent.com/3874767/164200955-7413dcac-19c7-4a26-9e09-155fd2832d03.png)

```
convert -size 328x604 xc:white PNG32:white.png
convert logo.png -resize "280^>" small_logo.png
composite -gravity center -compose over small_logo.png white.png wizard_long.png
```

<a rel="license" href="http://creativecommons.org/licenses/by-nc/4.0/"><img alt="Creative Commons License" style="border-width:0" src="https://i.creativecommons.org/l/by-nc/4.0/88x31.png" /></a><br />This work is licensed under a <a rel="license" href="http://creativecommons.org/licenses/by-nc/4.0/">Creative Commons Attribution-NonCommercial 4.0 International License</a>.
