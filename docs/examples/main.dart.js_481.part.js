((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,A={
i3(d,e,f,g){return new A.cXd(g,f,e,d,null)},
owt(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.J;;x=t){v={}
if(x instanceof E.AW){u=x.gUv()
if(u==null){v=d.fy
if(v==null)v=B.M(B.cC(r+B.b_(d).N(0)+"#"+B.dc(d)))
v=new B.y(0,0,0+v.a,0+v.b)}else v=u.bL(w)
return v}v.a=null
v.b=0
x.e4(new A.k7q(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.M(B.cC(r+B.b_(d).N(0)+"#"+B.dc(d)))
return new B.y(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.e9){v=s.a
w=new B.p(w.a+v.a,w.b+v.b)}}},
nNq(d,e,f){var x
switch(d.a){case 0:x=C.oK
break
case 1:x=new B.v(e,0)
break
case 2:x=new B.v(e/2,0)
break
case 3:x=f>1?new B.v(0,e/(f-1)):C.oK
break
case 4:if(f>0){x=e/f
x=new B.v(x/2,x)}else x=C.oK
break
case 5:if(f>0){x=e/(f+1)
x=new B.v(x,x)}else x=C.oK
break
default:x=null}return x},
cXd:function cXd(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
US:function US(d,e,f){this.dw$=d
this.ae$=e
this.a=f},
bns:function bns(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.M=d
_.Y=e
_.U=f
_.ah=g
_.am=h
_.aB=i
_.aJ=j
_.b3=k
_.cr$=l
_.a1$=m
_.bu$=n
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
k7r:function k7r(){},
k7q:function k7q(d){this.a=d},
k7s:function k7s(){},
k7u:function k7u(){},
k7t:function k7t(){},
k7w:function k7w(){},
k7v:function k7v(){},
jjx:function jjx(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dQx:function dQx(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
cfp:function cfp(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
esx:function esx(){},
esy:function esy(){}},D
B=c[0]
C=c[2]
E=c[347]
A=a.updateHolder(c[308],A)
D=c[381]
A.cXd.prototype={
aK(d){var x=B.dx(d)
x=new A.bns(C.y,D.L,this.r,D.L,this.x,this.y,x,C.c,0,null,null,new B.be(),B.aT())
x.aI()
x.D(0,null)
return x},
b_(d,e){var x
y.l.a(e)
e.si1(C.y)
e.siL(D.L)
e.so7(this.r)
e.saFt(D.L)
e.sGq(this.x)
e.saAn(this.y)
x=B.dx(d)
e.sbU(x)
e.saGf(C.c)}}
A.US.prototype={}
A.bns.prototype={
si1(d){if(this.M===d)return
this.M=d
this.ag()},
siL(d){if(this.Y===d)return
this.Y=d
this.ag()},
so7(d){if(this.U===d)return
this.U=d
this.ag()},
saFt(d){if(this.ah===d)return
this.ah=d
this.ag()},
sGq(d){if(this.am===d)return
this.am=d
this.ag()},
saAn(d){if(this.aB===d)return
this.aB=d
this.ag()},
sbU(d){if(this.aJ==d)return
this.aJ=d
this.ag()},
saGf(d){if(this.b3===d)return
this.b3=d
this.ag()},
ganL(){switch(this.M.a){case 0:var x=this.aJ===C.D
break
case 1:x=this.b3===C.jj
break
default:x=null}return x},
ganK(){switch(this.M.a){case 0:var x=this.b3===C.jj
break
case 1:x=this.aJ===C.D
break
default:x=null}return x},
eR(d){if(!(d.b instanceof A.US))d.b=new A.US(null,null,C.J)},
ccT(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.M.a){case 0:x=new B.dl([o,m,n,l])
break
case 1:x=new B.dl([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.k7r()
s=x.$1(p.ganL()?v:w)
r=x.$1(p.ganL()?w:v)
q=x.$1(p.ganK()?t:u)
return new B.dl([s,r,q,x.$1(p.ganK()?u:t)])},
bMD(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof E.AW){w=x.A$
if(w==null)break
v=w.gc6()
u=C.aE.dQ(w.dy,e,v)
t=y.b.a(f.b9(0,u))
s=x.a8.a_(x.al).mm(t)
v=s.a
r=s.b
return new B.y(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jU)||x.A$==null)break
v=x.A$
v.toString}return new B.y(0,0,0+f.a,0+f.b)},
aWj(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.M===C.y,i=j?new B.D(0,a2.b,0,1/0):new B.D(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.cfp(B.a([],f)),d=k.a1$,a0=B.ah(k).l("ay.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.ccT(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.U
q=C.d.gb5(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.cfp(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.U
q=C.d.gb5(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.dQx(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ae$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.H)(g),++p)g[p].cI4(k.aB)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.am-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.jjx(g,o,a2.aG(j?new B.E(n,m):new B.E(m,n)),m)},
cf(d){return this.aWj(d,this.gbMC(),new A.k7s()).c},
b1(d){var x
switch(this.M.a){case 0:x=this.aN2(new A.k7u())
break
case 1:x=this.cf(new B.D(0,1/0,0,d)).a
break
default:x=null}return x},
aV(d){var x
switch(this.M.a){case 0:x=this.cf(D.cq).a
break
case 1:x=this.cf(new B.D(0,1/0,0,d)).a
break
default:x=null}return x},
aT(d){var x
switch(this.M.a){case 0:x=this.cf(new B.D(0,d,0,1/0)).b
break
case 1:x=this.aN2(new A.k7t())
break
default:x=null}return x},
aZ(d){var x
switch(this.M.a){case 0:x=this.cf(new B.D(0,d,0,1/0)).b
break
case 1:x=this.cf(D.cq).b
break
default:x=null}return x},
aN2(d){var x,w=this.a1$,v=B.ah(this).l("ay.1"),u=0
while(w!=null){u=Math.max(u,B.f9(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ae$}return u},
ib(d){return this.vc(d)},
bB(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aWj(y.a.a(B.O.prototype.ga6.call(a5)),new A.k7v(),new A.k7w())
a5.fy=a6.c
x=a5.M===C.y
w=x?a5.gL().a:a5.gL().b
v=x?a5.gL().b:a5.gL().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.nNq(a5.ah,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.Y
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.nNq(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.ganL()?w-d-a1.b:d
a3=n+a1.f
a4=a5.ganK()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.p(a2,a4):new B.p(a4,a2)
d+=a1.b}n+=l.c}},
cM(d,e){return this.i0(d,e)},
J(d,e){return this.hO(d,e)}}
A.jjx.prototype={}
A.dQx.prototype={}
A.cfp.prototype={
cI4(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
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
A.esx.prototype={
aU(d){var x,w,v
this.dN(d)
x=this.a1$
for(w=y.B;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ae$}},
aw(){var x,w,v
this.dO()
x=this.a1$
for(w=y.B;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.esy.prototype={}
var z=a.updateTypes(["r(r)","y(I,D,E)"])
A.k7r.prototype={
$1(d){return Math.max(0,d)},
$S:5}
A.k7q.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:34}
A.k7s.prototype={
$2(d,e){return d.a3(C.aE,e,d.gc6())},
$S:52}
A.k7u.prototype={
$1(d){return d.a3(C.aZ,1/0,d.gb8())},
$S:30}
A.k7t.prototype={
$1(d){return d.a3(C.bc,1/0,d.gbf())},
$S:30}
A.k7w.prototype={
$2(d,e){d.bo(e,!0)
return d.gL()},
$S:52}
A.k7v.prototype={
$3(d,e,f){return A.owt(d)},
$S:1615};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.bns.prototype,"gbMC",0,3,null,["$3"],["bMD"],1,0,0)
w(v,"gb8","b1",0)
w(v,"gaF","aV",0)
w(v,"gbf","aT",0)
w(v,"gbb","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.cXd,B.dj)
v(A.US,B.dO)
v(A.esx,B.I)
v(A.esy,A.esx)
v(A.bns,A.esy)
u(B.d7,[A.k7r,A.k7q,A.k7u,A.k7t,A.k7v])
u(B.dV,[A.k7s,A.k7w])
u(B.a8,[A.jjx,A.dQx,A.cfp])
x(A.esx,B.ay)
w(A.esy,B.bj)})()
B.cz(b.typeUniverse,JSON.parse('{"US":{"dO":["I"],"e9":[],"fc":["I"],"eU":[]},"cXd":{"dj":[],"aU":[],"b":[]},"bns":{"bj":["I","US"],"I":[],"ay":["I","US"],"O":[],"aY":[],"ay.1":"US","bj.1":"US","bj.0":"I","ay.0":"I"}}'))
var y={a:B.L("D"),v:B.L("o<dQx>"),o:B.L("o<cfp>"),h:B.L("o<r>"),b:B.L("p"),B:B.L("US"),l:B.L("bns")}};
(a=>{a["We7j62SQxIjQodyE/bJRUqlgp1M="]=a.current})($__dart_deferred_initializers__);