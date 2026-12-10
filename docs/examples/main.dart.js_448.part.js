((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,E,F,A={
h6(d,e,f,g){return new A.ciP(g,f,e,d,null)},
lCe(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.M;;x=t){v={}
if(x instanceof F.xm){u=x.gQq()
if(u==null){v=d.fy
if(v==null)v=B.P(B.ca(r+B.aS(d).I(0)+"#"+B.cO(d)))
v=new B.F(0,0,0+v.a,0+v.b)}else v=u.cl(w)
return v}v.a=null
v.b=0
x.dQ(new A.iat(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.P(B.ca(r+B.aS(d).I(0)+"#"+B.cO(d)))
return new B.F(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.dR){v=s.a
w=new B.r(w.a+v.a,w.b+v.b)}}},
l_m(d,e,f){var x
switch(d.a){case 0:x=C.rX
break
case 1:x=new B.B(e,0)
break
case 2:x=new B.B(e/2,0)
break
case 3:x=f>1?new B.B(0,e/(f-1)):C.rX
break
case 4:if(f>0){x=e/f
x=new B.B(x/2,x)}else x=C.rX
break
case 5:if(f>0){x=e/(f+1)
x=new B.B(x,x)}else x=C.rX
break
default:x=null}return x},
ciP:function ciP(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
Ox:function Ox(d,e,f){this.dq$=d
this.a8$=e
this.a=f},
aZ2:function aZ2(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.H=d
_.W=e
_.T=f
_.ac=g
_.ai=h
_.ar=i
_.aw=j
_.aN=k
_.ci$=l
_.X$=m
_.br$=n
_.dy=o
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=p
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
iau:function iau(){},
iat:function iat(d){this.a=d},
iav:function iav(){},
iax:function iax(){},
iaw:function iaw(){},
iaz:function iaz(){},
iay:function iay(){},
hxE:function hxE(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
d20:function d20(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
bHM:function bHM(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
dwl:function dwl(){},
dwm:function dwm(){}}
B=c[0]
C=c[2]
D=c[339]
E=c[425]
F=c[312]
A=a.updateHolder(c[297],A)
A.ciP.prototype={
aE(d){var x=B.db(d)
x=new A.aZ2(C.L,D.X,this.r,D.X,this.x,this.y,x,C.d,0,null,null,new B.bb(),B.aV())
x.aD()
x.F(0,null)
return x},
aW(d,e){var x
y.l.a(e)
e.shY(C.L)
e.si2(D.X)
e.snZ(this.r)
e.saxx(D.X)
e.sDL(this.x)
e.sasS(this.y)
x=B.db(d)
e.sbY(x)
e.sayb(C.d)}}
A.Ox.prototype={}
A.aZ2.prototype={
shY(d){if(this.H===d)return
this.H=d
this.ad()},
si2(d){if(this.W===d)return
this.W=d
this.ad()},
snZ(d){if(this.T===d)return
this.T=d
this.ad()},
saxx(d){if(this.ac===d)return
this.ac=d
this.ad()},
sDL(d){if(this.ai===d)return
this.ai=d
this.ad()},
sasS(d){if(this.ar===d)return
this.ar=d
this.ad()},
sbY(d){if(this.aw==d)return
this.aw=d
this.ad()},
sayb(d){if(this.aN===d)return
this.aN=d
this.ad()},
gahr(){switch(this.H.a){case 0:var x=this.aw===C.I
break
case 1:x=this.aN===C.jq
break
default:x=null}return x},
gahq(){switch(this.H.a){case 0:var x=this.aN===C.jq
break
case 1:x=this.aw===C.I
break
default:x=null}return x},
eJ(d){if(!(d.b instanceof A.Ox))d.b=new A.Ox(null,null,C.M)},
bVO(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.H.a){case 0:x=new B.dG([o,m,n,l])
break
case 1:x=new B.dG([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.iau()
s=x.$1(p.gahr()?v:w)
r=x.$1(p.gahr()?w:v)
q=x.$1(p.gahq()?t:u)
return new B.dG([s,r,q,x.$1(p.gahq()?u:t)])},
bwt(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof F.xm){w=x.v$
if(w==null)break
v=w.gcg()
u=C.aD.dH(w.dy,e,v)
t=y.b.a(f.b1(0,u))
s=x.a9.V(x.ao).lh(t)
v=s.a
r=s.b
return new B.F(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jO)||x.v$==null)break
v=x.v$
v.toString}return new B.F(0,0,0+f.a,0+f.b)},
aMh(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.H===C.L,i=j?new B.E(0,a2.b,0,1/0):new B.E(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.bHM(B.a([],f)),d=k.X$,a0=B.a6(k).k("al.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.bVO(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.T
q=C.e.gba(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.bHM(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.T
q=C.e.gba(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.d20(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).a8$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.J)(g),++p)g[p].cmW(k.ar)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ai-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.hxE(g,o,a2.aC(j?new B.y(n,m):new B.y(m,n)),m)},
ca(d){return this.aMh(d,this.gbws(),new A.iav()).c},
b0(d){var x
switch(this.H.a){case 0:x=this.aEm(new A.iax())
break
case 1:x=this.ca(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aR(d){var x
switch(this.H.a){case 0:x=this.ca(E.c2).a
break
case 1:x=this.ca(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aQ(d){var x
switch(this.H.a){case 0:x=this.ca(new B.E(0,d,0,1/0)).b
break
case 1:x=this.aEm(new A.iaw())
break
default:x=null}return x},
aV(d){var x
switch(this.H.a){case 0:x=this.ca(new B.E(0,d,0,1/0)).b
break
case 1:x=this.ca(E.c2).b
break
default:x=null}return x},
aEm(d){var x,w=this.X$,v=B.a6(this).k("al.1"),u=0
while(w!=null){u=Math.max(u,B.eO(d.$1(w)))
x=w.b
x.toString
w=v.a(x).a8$}return u},
ih(d){return this.ut(d)},
bE(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aMh(y.a.a(B.L.prototype.ga1.call(a5)),new A.iay(),new A.iaz())
a5.fy=a6.c
x=a5.H===C.L
w=x?a5.gJ().a:a5.gJ().b
v=x?a5.gJ().b:a5.gJ().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.l_m(a5.ac,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.W
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.l_m(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gahr()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gahq()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.r(a2,a4):new B.r(a4,a2)
d+=a1.b}n+=l.c}},
cV(d,e){return this.hM(d,e)},
R(d,e){return this.hB(d,e)}}
A.hxE.prototype={}
A.d20.prototype={}
A.bHM.prototype={
cmW(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
for(x=l.a,w=x.length,v=d.a,u=1/0,t=1/0,s=0;s<w;++s){r=x[s]
q=l.c
p=r.c
o=q-p
switch(v){case 0:n=0
break
case 1:n=o
break
case 2:n=o/2
break
default:n=null}r.f=n
m=r.d.a
u=Math.min(u,n+m[2])
t=Math.min(t,q-n-p+m[3])}l.d=isFinite(u)?u:0
l.e=isFinite(t)?t:0}}
A.dwl.prototype={
aM(d){var x,w,v
this.dI(d)
x=this.X$
for(w=y.B;x!=null;){x.aM(d)
v=x.b
v.toString
x=w.a(v).a8$}},
aq(){var x,w,v
this.dJ()
x=this.X$
for(w=y.B;x!=null;){x.aq()
v=x.b
v.toString
x=w.a(v).a8$}}}
A.dwm.prototype={}
var z=a.updateTypes(["q(q)","F(C,E,y)"])
A.iau.prototype={
$1(d){return Math.max(0,d)},
$S:4}
A.iat.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:30}
A.iav.prototype={
$2(d,e){return d.a2(C.aD,e,d.gcg())},
$S:44}
A.iax.prototype={
$1(d){return d.a2(C.aY,1/0,d.gb7())},
$S:35}
A.iaw.prototype={
$1(d){return d.a2(C.b9,1/0,d.gbf())},
$S:35}
A.iaz.prototype={
$2(d,e){d.bv(e,!0)
return d.gJ()},
$S:44}
A.iay.prototype={
$3(d,e,f){return A.lCe(d)},
$S:1451};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.aZ2.prototype,"gbws",0,3,null,["$3"],["bwt"],1,0,0)
w(v,"gb7","b0",0)
w(v,"gaB","aR",0)
w(v,"gbf","aQ",0)
w(v,"gbd","aV",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.ciP,B.dj)
v(A.Ox,B.dx)
v(A.dwl,B.C)
v(A.dwm,A.dwl)
v(A.aZ2,A.dwm)
u(B.cT,[A.iau,A.iat,A.iax,A.iaw,A.iay])
u(B.dJ,[A.iav,A.iaz])
u(B.a0,[A.hxE,A.d20,A.bHM])
x(A.dwl,B.al)
w(A.dwm,B.be)})()
B.cl(b.typeUniverse,JSON.parse('{"Ox":{"dx":["C"],"dR":[],"eM":["C"],"eq":[]},"ciP":{"dj":[],"aY":[],"b":[]},"aZ2":{"be":["C","Ox"],"C":[],"al":["C","Ox"],"L":[],"b_":[],"al.1":"Ox","be.1":"Ox","be.0":"C","al.0":"C"}}'))
var y={a:B.K("E"),v:B.K("p<d20>"),o:B.K("p<bHM>"),h:B.K("p<q>"),b:B.K("r"),B:B.K("Ox"),l:B.K("aZ2")}};
(a=>{a["2iMPfVW7RbKArl3BO3VF/k06Mx8="]=a.current})($__dart_deferred_initializers__);