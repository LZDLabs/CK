#!/usr/bin/env bash
# Compila, testa e instala um projeto CMake.
#
# Uso: build-system/cpp.sh PROJETO [opções] [-- argumentos extras do cmake]
#   --type Release|Debug|RelWithDebInfo   (padrão Release)
#   --lib static|shared                   (padrão static)
#   --compiler gcc|clang                  (padrão gcc)
#   --arch native|arm64                   (padrão native)
#   --sanitize address|thread             ASan+UBSan ou TSan; força Debug
#   --out DIR    build e instalação       (padrão PROJETO/build/<config>)
#   --no-test
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/lib/common.sh"
usage() { sed -n '4,11p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

SRC='' TYPE=Release LIB=static CC_=gcc ARCH=native SAN='' OUT='' TEST=1 EXTRA=()
while (($#)); do case $1 in
  --type) TYPE=${2:?}; shift 2 ;; --lib) LIB=${2:?}; shift 2 ;;
  --compiler) CC_=${2:?}; shift 2 ;; --arch) ARCH=${2:?}; shift 2 ;;
  --sanitize) SAN=${2:?}; TYPE=Debug; shift 2 ;; --out) OUT=${2:?}; shift 2 ;;
  --no-test) TEST=0; shift ;; --) shift; EXTRA=("$@"); break ;;
  -h|--help) usage; exit 0 ;; -*) die "opção desconhecida: $1" ;;
  *) [[ -z $SRC ]] || die "só um projeto por vez"; SRC=$1; shift ;;
esac; done
[[ -n $SRC ]] || { usage >&2; exit 2; }
[[ -f $SRC/CMakeLists.txt ]] || die "$SRC não tem CMakeLists.txt"
need cmake; need ninja

args=(-G Ninja "-DCMAKE_BUILD_TYPE=$TYPE" -DCMAKE_EXPORT_COMPILE_COMMANDS=ON)
case $LIB in static) args+=(-DBUILD_SHARED_LIBS=OFF) ;; shared) args+=(-DBUILD_SHARED_LIBS=ON) ;; *) die "--lib static|shared" ;; esac
case $ARCH in
  native) case $CC_ in
      gcc) args+=(-DCMAKE_C_COMPILER=gcc -DCMAKE_CXX_COMPILER=g++) ;;
      clang) args+=(-DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++) ;;
      *) die "--compiler gcc|clang" ;; esac ;;
  arm64) need aarch64-linux-gnu-g++ "scripts/install/linux.sh --cross-arm64"
      CC_=gcc; args+=("-DCMAKE_TOOLCHAIN_FILE=$LZ_ROOT/build-system/cmake/aarch64-linux-gnu.cmake") ;;
  *) die "--arch native|arm64" ;;
esac
case $SAN in
  '') ;; address) f='-fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer' ;;
  thread) f='-fsanitize=thread' ;; *) die "--sanitize address|thread" ;;
esac
[[ -n $SAN ]] && args+=("-DCMAKE_C_FLAGS=$f" "-DCMAKE_CXX_FLAGS=$f")
have ccache && args+=(-DCMAKE_C_COMPILER_LAUNCHER=ccache -DCMAKE_CXX_COMPILER_LAUNCHER=ccache)

name="$ARCH-$CC_-$TYPE-$LIB${SAN:+-$SAN}"
OUT="${OUT:-$SRC/build/$name}"
log "$SRC → $OUT ($name)"
cmake -S "$SRC" -B "$OUT" "${args[@]}" "${EXTRA[@]}"
cmake --build "$OUT" --parallel
if ((TEST)); then ctest --test-dir "$OUT" --output-on-failure --no-tests=error; fi
cmake --install "$OUT" --prefix "$OUT/install"
log "instalado em $OUT/install"
