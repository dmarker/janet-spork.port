PORTNAME=	janet-spork
DISTVERSIONPREFIX=	v
# I append `+YYYYMMDD` of commit in GH_TAGNAME below. I like this format because
# it will sort correctly and `pkg version -t 1.2.0+20261113 1.2.0` shows this.
# If you had a "-g" for git or whatever it sorts wrong, and it can't be in
# DISTVERSION. Also it indicates the date *past* the tag with a "+".
DISTVERSION=	1.2.0+20261113
CATEGORIES=	lang

MAINTAINER=	dave@freedave.net
COMMENT=	Janet Utilities (not quite stdlib)
WWW=		https://github.com/janet-lang/spork

LICENSE=	MIT
LICENSE_FILE=	${WRKSRC}/LICENSE

BUILD_DEPENDS=	janet>=1.38.0:lang/janet
RUN_DEPENDS=	janet>=1.38.0:lang/janet \
		git:devel/git

USE_GITHUB=	yes
GH_ACCOUNT=	janet-lang
GH_PROJECT=	spork
# This project doesn't get version updates often so I like to update periodically.
# But SHA don't sort correctly which is why you see a +YYYYMMDD above in DISTVERSION.
# Pick the date of the commit below.
GH_TAGNAME=	c55a6f2

MAKE_ENV=	JANET_PATH="../${_JANET_PATH}"

# OK this works, and the file is much easier to deal with, keep eye out for:
# 	${WRKSRC}/jpm_tree/bin/* ! *.h -> ${PREFIX}/bin/*
# 	${WRKSRC}/jpm_tree/*.h -> ${PREFIX}/include/*.h
# 	${WRKSRC}/jpm_tree/bundle/* -> ${PREFIX}/lib/janet/bundle/*
# 	${WRKSRC}/jpm_tree/spork/* -> ${PREFIX}/lib/janet/spork/*
# 	${WRKSRC}/jpm_tree/man/*.1 -> ${PREFIX}/share/man/man1/*.1.gz
#
# Notice the build system gzipped the man page too :)
SUB_FILES=	manifest.jdn
SUB_LIST=	GH_TAGNAME=${GH_TAGNAME} \
		DISTVERSION=${DISTVERSION}

_JANET_PATH=jpm_tree

# This appears to be the only place we may need to alter prefix even though the
# default is probably right.
post-patch:
	@${REINPLACE_CMD} s,"%%PREFIX%%","${PREFIX}", ${WRKSRC}/spork/cc.janet

# remove un-necessary files here so they won't even be in pkg-plist
do-build:
	${MKDIR} ${WRKDIR}/${_JANET_PATH}
	cd ${WRKSRC} && ${SETENV} ${MAKE_ENV} ${LOCALBASE}/bin/janet --install .
	${RM} ${WRKDIR}/${_JANET_PATH}/spork/.keep-spork
	${RM} ${WRKDIR}/${_JANET_PATH}/bundle/spork/init.janet

post-build:
.	for exe in janet-format janet-netrepl janet-pm
	${REINPLACE_CMD} s,"${WRKDIR}/${_JANET_PATH}","${PREFIX}/lib/janet",g ${WRKDIR}/${_JANET_PATH}/bin/${exe}
.	endfor

do-install:
	cd ${WRKDIR}/jpm_tree && ${COPYTREE_BIN} . ${STAGEDIR}${PREFIX}/include/janet "-name *\.h"
	cd ${WRKDIR}/jpm_tree/bin && ${COPYTREE_BIN} . ${STAGEDIR}${PREFIX}/bin
	cd ${WRKDIR}/jpm_tree/bundle && ${COPYTREE_SHARE} . ${STAGEDIR}${PREFIX}/lib/janet/bundle
	cd ${WRKDIR}/jpm_tree/spork && ${COPYTREE_SHARE} . ${STAGEDIR}${PREFIX}/lib/janet/spork
	${INSTALL_MAN} ${WRKDIR}/jpm_tree/man/man1/janet-pm.1 ${STAGEDIR}${PREFIX}/share/man/man1
	${INSTALL_DATA} ${WRKDIR}/manifest.jdn ${STAGEDIR}${PREFIX}/lib/janet/bundle/spork

do-test:
	cd ${WRKSRC} && ${SETENV} ${MAKE_ENV} ${LOCALBASE}/bin/janet -l ./bundle -e '(check)'

.include <bsd.port.mk>
