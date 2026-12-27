((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
rUG(d){var x,w,v=B.a([],y.k)
for(x=J.S(d);x.B();){w=x.gF()
if(w.b!==D.PI)v.push(w.a)}return C.d.ar(v,"\n")},
jU:function jU(d,e){this.a=d
this.b=e},
Dp:function Dp(d,e,f){this.a=d
this.b=e
this.c=f},
Cn(d,e,f,g,h,i,j){var x=y.o,w=B.aD(i,j),v=h==null?new A.j7a(j):h
return new A.n1(d,f,!0,v,w,g,E.eQ,B.af(x),B.af(x),$.a2(),j.n("n1<0>"))},
uxS(d,e){return J.WP(d,e)},
cw:function cw(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.$ti=i},
anX:function anX(d,e){this.a=d
this.b=e},
n1:function n1(d,e,f,g,h,i,j,k,l,m,n){var _=this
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
j7a:function j7a(d){this.a=d},
j7d:function j7d(d,e){this.a=d
this.b=e},
j7b:function j7b(d,e){this.a=d
this.b=e},
j7c:function j7c(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,E
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[445],A)
D=c[1434]
E=c[537]
A.jU.prototype={
aa(){return"RawLineChange."+this.b}}
A.Dp.prototype={}
A.cw.prototype={
gds(){return this.b}}
A.anX.prototype={
aa(){return"RawDataTableSelection."+this.b}}
A.n1.prototype={
sCJ(d){var x,w,v,u,t=this,s=B.aD(d,B.aw(t).n("n1.R"))
t.e=s
x=B.af(y.o)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,B.z)(s),++u)x.G(0,v.$1(s[u]))
s=x.gn3(x)
t.z.IF(s,!1)
t.Q.IF(s,!1)
t.aFo(!0)},
sEh(d){if(d===this.w)return
this.w=d
this.a6t()},
iw(d,e){var x=this
if(C.d.jR(x.a,new A.j7d(x,e)).d==null)return
if(x.x!==e){x.x=e
x.y=E.eQ}else if(x.y===E.eQ)x.y=E.nY
else{x.x=null
x.y=E.eQ}x.a6t()},
gBg(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.at
if(l!=null)return l
x=m.b
w=B.aw(m)
v=B.a([],w.n("n<n1.R>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,B.z)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.d.jR(m.a,new A.j7b(m,o)).d
u.toString
t=B.ax(y.o,y.e)
for(s=m.d,n=0;n<v.length;++n)t.a1(0,s.$1(v[n]),n)
C.d.iw(v,new A.j7c(m,u,m.y===E.eQ?1:-1,t))}return m.at=B.qz(v,w.n("n1.R"))},
sbTS(d){var x=this,w=x.r,v=x.f
if(v==null)v=0
x.f=d
x.r=d==null?0:C.r.iC(w*v,d)
x.aFo(!0)},
gi4(){var x=this.f
if(x==null||this.gBg().length===0)return 1
return C.r.iC(this.gBg().length+x-1,x)},
rR(d){var x=this,w=C.r.E(d,0,x.gi4()-1)
if(w===x.r)return
x.r=w
x.R()},
gp6(){var x,w=this,v=w.f
if(v==null)return w.gBg()
x=w.r*v
if(x>=w.gBg().length)return E.iz
return C.d.jM(w.gBg(),x,C.r.E(x+v,0,w.gBg().length))},
W2(d){return this.z.k(0,this.d.$1(d))},
gbZD(){var x,w,v,u,t=this,s=B.aw(t),r=s.n("n<n1.R>"),q=B.a([],r)
for(x=t.gBg(),w=x.length,v=0;v<w;++v){u=x[v]
if(t.W2(u))q.push(u)}r=B.a([],r)
for(x=t.e,w=x.length,v=0;v<x.length;x.length===w||(0,B.z)(x),++v){u=x[v]
if(t.W2(u)&&!C.d.k(q,u))r.push(u)}s=B.aD(q,s.n("n1.R"))
C.d.D(s,r)
return s},
gAh(){return this.z.a},
bWf(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.as
if(e&&n!=null){x=B.a([],y.h)
for(w=q.gBg(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.d.d7(x,n)
s=C.d.d7(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.D(0,C.d.jM(x,r,(p?s:t)+1))
q.R()
return}}p=q.z
if(!p.av(0,o))p.G(0,o)
q.as=o
q.R()},
gql(){var x=this.gp6(),w=new B.aP(x,this.gaeV(),B.aL(x).n("aP<1>")).gab(0)
if(w===0)return D.Wq
return w===x.length?D.oM:D.Ds},
yh(){var x,w,v,u,t=this,s=B.a([],y.h)
for(x=t.gp6(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,B.z)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gql()===D.oM)x.zb(s)
else x.D(0,s)
t.R()},
bWh(d){var x=this.d.$1(d),w=this.Q
if(!w.av(0,x))w.G(0,x)
this.R()},
aFo(d){var x=this
x.at=null
x.r=d?C.r.E(x.r,0,x.gi4()-1):0
x.R()},
a6t(){return this.aFo(!1)}}
var z=a.updateTypes(["~(y)","w(ac?)","~()"])
A.j7a.prototype={
$1(d){return d},
$S(){return this.a.n("ac(0)")}}
A.j7d.prototype={
$1(d){return d.a===this.b},
$S(){return B.aw(this.a).n("w(cw<n1.R>)")}}
A.j7b.prototype={
$1(d){return d.a===this.b},
$S(){return B.aw(this.a).n("w(cw<n1.R>)")}}
A.j7c.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=A.uxS(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.u(0,x.$1(d))
w.toString
x=u.u(0,x.$1(e))
x.toString
x=C.r.eX(w,x)
u=x}return u},
$S(){return B.aw(this.a).n("y(n1.R,n1.R)")}};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=A.n1.prototype,"gpC","rR",0)
x(v,"gaeV","W2",1)
w(v,"gEl","yh",2)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.hb,[A.jU,A.anX])
x(B.ac,[A.Dp,A.cw])
w(A.n1,B.op)
x(B.db,[A.j7a,A.j7d,A.j7b])
w(A.j7c,B.dV)})()
B.ci(b.typeUniverse,JSON.parse('{"jU":{"at":[]},"anX":{"at":[]},"n1":{"X":[],"n1.R":"1"}}'))
var y={h:B.N("n<ac>"),k:B.N("n<m>"),o:B.N("ac"),e:B.N("y")};(function constants(){D.PI=new A.jU(1,"removed")
D.fR=new A.jU(0,"added")
D.Wq=new A.anX(0,"none")
D.Ds=new A.anX(1,"some")
D.oM=new A.anX(2,"all")})()};
(a=>{a["qJJT3nxJaW15ldRixVyFAS5OEM0="]=a.current})($__dart_deferred_initializers__);