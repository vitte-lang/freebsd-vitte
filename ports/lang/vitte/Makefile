PORTNAME=	vitte
DISTVERSION=	1.0.12.2026.3
CATEGORIES=	lang

MAINTAINER=	ports@vitte-lang.org
COMMENT=	Native compiler and command-line tools for the Vitte language
WWW=		https://vitte-lang.org/

LICENSE=	GPLv3 VFPL
LICENSE_COMB=	dual
LICENSE_NAME_VFPL=	VitteFoundation Public License Version 1.0
LICENSE_FILE_GPLv3=	${WRKSRC}/COPYING
LICENSE_FILE_VFPL=	${WRKSRC}/LICENSE
LICENSE_PERMS_VFPL=	dist-mirror dist-sell pkg-mirror pkg-sell

BUILD_DEPENDS=	qbe:devel/qbe
RUN_DEPENDS=	qbe:devel/qbe

USES=		compiler:c11 gmake python:3.10+ shebangfix
USE_GITHUB=	yes
GH_ACCOUNT=	vitte-lang
GH_TAGNAME=	36a0470df426c839be6ea84b3c3306a521e30b48
WRKSRC=		${WRKDIR}/vitte-${GH_TAGNAME}

SHEBANG_FILES=	scripts/vitte_cli.py scripts/vitte_packages.py
SUB_FILES=	vitte
SUB_LIST=	PREFIX=${PREFIX}
TEST_TARGET=	check

VITTE_VERSION=	1.0_12.2026_3

.if ${MACHINE_ARCH} == "amd64"
VITTE_ARCH=	x86_64
.elif ${MACHINE_ARCH} == "aarch64"
VITTE_ARCH=	aarch64
.endif

ONLY_FOR_ARCHS=	amd64 aarch64

MAKE_ARGS=	ARCH=${VITTE_ARCH} \
		DEFAULT_TARGET=${VITTE_ARCH} \
		VERSION=${VITTE_VERSION} \
		CC=${CC} \
		QBE=${LOCALBASE}/bin/qbe \
		CFLAGS="${CFLAGS} -std=c11 -D_XOPEN_SOURCE=700 -Iinclude -Wall -Wextra -Werror -pedantic -Wno-unused-parameter" \
		LDFLAGS="${LDFLAGS}"

do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/bin
	${INSTALL_PROGRAM} ${WRKSRC}/.bin/vittec ${STAGEDIR}${PREFIX}/bin/vittec
	${INSTALL_SCRIPT} ${WRKDIR}/vitte ${STAGEDIR}${PREFIX}/bin/vitte
	${MKDIR} ${STAGEDIR}${PREFIX}/libexec/vitte/package-keys
	${INSTALL_SCRIPT} ${WRKSRC}/scripts/vitte ${STAGEDIR}${PREFIX}/libexec/vitte/vitte
	${INSTALL_SCRIPT} ${WRKSRC}/scripts/vitte_cli.py ${STAGEDIR}${PREFIX}/libexec/vitte/vitte_cli.py
	${INSTALL_SCRIPT} ${WRKSRC}/scripts/vitte_packages.py ${STAGEDIR}${PREFIX}/libexec/vitte/vitte_packages.py
	${INSTALL_DATA} ${WRKSRC}/scripts/package-keys/*.pem ${STAGEDIR}${PREFIX}/libexec/vitte/package-keys/
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/vitte/package
	${INSTALL_DATA} ${WRKSRC}/VERSION ${STAGEDIR}${PREFIX}/lib/vitte/VERSION
	${INSTALL_DATA} ${WRKSRC}/rt/vitte.c ${WRKSRC}/rt/vitte_io.c ${WRKSRC}/rt/vitte.h ${STAGEDIR}${PREFIX}/lib/vitte/
	${MKDIR} ${STAGEDIR}${PREFIX}/share/doc/vitte ${STAGEDIR}${PREFIX}/share/licenses/vitte
	${INSTALL_DATA} ${WRKSRC}/CLI_SYSTEM.md ${WRKSRC}/PACKAGE_MANAGER.md ${STAGEDIR}${PREFIX}/share/doc/vitte/
	${INSTALL_DATA} ${WRKSRC}/rt/COPYING ${STAGEDIR}${PREFIX}/share/licenses/vitte/runtime-COPYING

.include <bsd.port.mk>
