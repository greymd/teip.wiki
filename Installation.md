# Installation instructions

## For i686, ARM, etc

### Built binaries
v1.0.0 has pre-build binary executables.
See [v1.0.0 release page](https://github.com/greymd/teip/releases/tag/v1.0.0).

```bash
$ wget https://github.com/greymd/teip/releases/download/v<VERSION>/teip-<VERSION>.<ARCH>.tar.gz
$ tar zxvf teip*.tar.gz
$ sudo install -m 755 bin/teip /usr/local/bin/teip
```

### Build from source

Since v1.1.0, pre-built binary is not prepared but `teip` works.
`libpcre` must be prepared before compiling because `teip` v1.1.0 or later are depending on it.
Here is the example for Ubuntu.

```bash
$ sudo apt install libpcre3-dev pkg-config
$ cargo build --release
```

### Build from source without dependencies
If the pre-built `libpcre` is not provided on your platform, build `libpcre` with C compiler.
Please make sure the compiler and other development tools are prepared.

```bash
$ gcc --version ; autoreconf --version ; make --version ; tar --version
## => Confirm all the tools have been on installed

$ cargo build --release
## => `teip` and `libpcre` will be built.
```