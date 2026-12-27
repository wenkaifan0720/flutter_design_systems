((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
u5w(d){var x,w,v=B.a([],y.k)
for(x=J.T(d);x.B();){w=x.gF()
if(w.b!==D.QL)v.push(w.a)}return C.d.ao(v,"\n")},
kz:function kz(d,e){this.a=d
this.b=e},
En:function En(d,e,f){this.a=d
this.b=e
this.c=f},
qj(d,e,f,g,h,i,j){var x=y.o,w=B.aD(i,j),v=h==null?new A.jFP(j):h
return new A.nJ(d,f,!0,v,w,g,E.f0,B.ah(x),B.ah(x),$.a1(),j.n("nJ<0>"))},
vMj(d,e){return J.Yu(d,e)},
bJ:function bJ(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.$ti=i},
aq9:function aq9(d,e){this.a=d
this.b=e},
nJ:function nJ(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=0
_.w=""
_.x=null
_.y=j
_.z=k
_.Q=l
_.at=_.as=null
_.id$=0
_.k1$=m
_.k3$=_.k2$=0
_.$ti=n},
jFP:function jFP(d){this.a=d},
jFS:function jFS(d,e){this.a=d
this.b=e},
jFQ:function jFQ(d,e){this.a=d
this.b=e},
jFR:function jFR(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,E
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[445],A)
D=c[1498]
E=c[469]
A.kz.prototype={
ab(){return"RawLineChange."+this.b}}
A.En.prototype={}
A.bJ.prototype={
gdn(){return this.b}}
A.aq9.prototype={
ab(){return"RawDataTableSelection."+this.b}}
A.nJ.prototype={
sDv(d){var x,w,v,u,t=this,s=B.aD(d,B.av(t).n("nJ.R"))
t.e=s
x=B.ah(y.o)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,B.D)(s),++u)x.G(0,v.$1(s[u]))
s=x.gno(x)
t.z.Jt(s,!1)
t.Q.Jt(s,!1)
t.aHG(!0)},
sEY(d){if(d===this.w)return
this.w=d
this.a7O()},
iv(d,e){var x=this
if(C.d.jI(x.a,new A.jFS(x,e)).d==null)return
if(x.x!==e){x.x=e
x.y=E.f0}else if(x.y===E.f0)x.y=E.ou
else{x.x=null
x.y=E.f0}x.a7O()},
gC_(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.at
if(l!=null)return l
x=m.b
w=B.av(m)
v=B.a([],w.n("o<nJ.R>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,B.D)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.d.jI(m.a,new A.jFQ(m,o)).d
u.toString
t=B.ax(y.o,y.e)
for(s=m.d,n=0;n<v.length;++n)t.a2(0,s.$1(v[n]),n)
C.d.iv(v,new A.jFR(m,u,m.y===E.f0?1:-1,t))}return m.at=B.rg(v,w.n("nJ.R"))},
sbYN(d){var x=this,w=x.r,v=x.f
if(v==null)v=0
x.f=d
x.r=d==null?0:C.w.ig(w*v,d)
x.aHG(!0)},
gii(){var x=this.f
if(x==null||this.gC_().length===0)return 1
return C.w.ig(this.gC_().length+x-1,x)},
tm(d){var x=this,w=C.w.D(d,0,x.gii()-1)
if(w===x.r)return
x.r=w
x.R()},
gp7(){var x,w=this,v=w.f
if(v==null)return w.gC_()
x=w.r*v
if(x>=w.gC_().length)return E.iX
return C.d.jY(w.gC_(),x,C.w.D(x+v,0,w.gC_().length))},
Xf(d){return this.z.k(0,this.d.$1(d))},
gc3w(){var x,w,v,u,t=this,s=B.av(t),r=s.n("o<nJ.R>"),q=B.a([],r)
for(x=t.gC_(),w=x.length,v=0;v<w;++v){u=x[v]
if(t.Xf(u))q.push(u)}r=B.a([],r)
for(x=t.e,w=x.length,v=0;v<x.length;x.length===w||(0,B.D)(x),++v){u=x[v]
if(t.Xf(u)&&!C.d.k(q,u))r.push(u)}s=B.aD(q,s.n("nJ.R"))
C.d.E(s,r)
return s},
gAZ(){return this.z.a},
c0a(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.as
if(e&&n!=null){x=B.a([],y.h)
for(w=q.gC_(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.d.de(x,n)
s=C.d.de(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.E(0,C.d.jY(x,r,(p?s:t)+1))
q.R()
return}}p=q.z
if(!p.aw(0,o))p.G(0,o)
q.as=o
q.R()},
gqO(){var x=this.gp7(),w=new B.aQ(x,this.gagl(),B.aN(x).n("aQ<1>")).gad(0)
if(w===0)return D.XH
return w===x.length?D.pp:D.Ef},
yT(){var x,w,v,u,t=this,s=B.a([],y.h)
for(x=t.gp7(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,B.D)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gqO()===D.pp)x.yQ(s)
else x.E(0,s)
t.R()},
b5Q(d){var x=this.d.$1(d),w=this.Q
if(!w.aw(0,x))w.G(0,x)
this.R()},
aHG(d){var x=this
x.at=null
x.r=d?C.w.D(x.r,0,x.gii()-1):0
x.R()},
a7O(){return this.aHG(!1)}}
var z=a.updateTypes(["~(w)","y(af?)","~()"])
A.jFP.prototype={
$1(d){return d},
$S(){return this.a.n("af(0)")}}
A.jFS.prototype={
$1(d){return d.a===this.b},
$S(){return B.av(this.a).n("y(bJ<nJ.R>)")}}
A.jFQ.prototype={
$1(d){return d.a===this.b},
$S(){return B.av(this.a).n("y(bJ<nJ.R>)")}}
A.jFR.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=A.vMj(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.v(0,x.$1(d))
w.toString
x=u.v(0,x.$1(e))
x.toString
x=C.w.f3(w,x)
u=x}return u},
$S(){return B.av(this.a).n("w(nJ.R,nJ.R)")}};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=A.nJ.prototype,"gpY","tm",0)
x(v,"gagl","Xf",1)
w(v,"gF2","yT",2)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.hy,[A.kz,A.aq9])
x(B.af,[A.En,A.bJ])
w(A.nJ,B.oS)
x(B.dn,[A.jFP,A.jFS,A.jFQ])
w(A.jFR,B.e9)})()
B.cB(b.typeUniverse,JSON.parse('{"kz":{"aw":[]},"aq9":{"aw":[]},"nJ":{"V":[],"nJ.R":"1"}}'))
var y={h:B.Q("o<af>"),k:B.Q("o<j>"),o:B.Q("af"),e:B.Q("w")};(function constants(){D.QL=new A.kz(1,"removed")
D.hb=new A.kz(0,"added")
D.XH=new A.aq9(0,"none")
D.Ef=new A.aq9(1,"some")
D.pp=new A.aq9(2,"all")})()};
(a=>{a["/6KGmAsqQHu5WRmca1nIBVXOOVU="]=a.current})($__dart_deferred_initializers__);