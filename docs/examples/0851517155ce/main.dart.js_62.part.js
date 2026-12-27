((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
qxv(d){var x,w,v=B.a([],y.k)
for(x=J.R(d);x.B();){w=x.gF()
if(w.b!==D.Nq)v.push(w.a)}return C.d.ar(v,"\n")},
k2:function k2(d,e){this.a=d
this.b=e},
C5:function C5(d,e,f){this.a=d
this.b=e
this.c=f},
El(d,e,f,g,h,i,j){var x=B.aF(i,j),w=h==null?new A.ir0(j):h
return new A.mb(d,f,!0,w,x,g,E.eI,B.an(y.o),$.a3(),j.m("mb<0>"))},
t3I(d,e){return J.UO(d,e)},
cT:function cT(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.$ti=i},
ake:function ake(d,e){this.a=d
this.b=e},
mb:function mb(d,e,f,g,h,i,j,k,l,m){var _=this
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
_.as=_.Q=null
_.id$=0
_.k1$=l
_.k3$=_.k2$=0
_.$ti=m},
ir0:function ir0(d){this.a=d},
ir3:function ir3(d,e){this.a=d
this.b=e},
ir1:function ir1(d,e){this.a=d
this.b=e},
ir2:function ir2(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,E
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[420],A)
D=c[1338]
E=c[514]
A.k2.prototype={
aa(){return"RawLineChange."+this.b}}
A.C5.prototype={}
A.cT.prototype={
gdr(){return this.b}}
A.ake.prototype={
aa(){return"RawDataTableSelection."+this.b}}
A.mb.prototype={
sC7(d){var x,w,v,u,t=this,s=B.aF(d,B.ar(t).m("mb.R"))
t.e=s
x=B.an(y.o)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,B.z)(s),++u)x.G(0,v.$1(s[u]))
t.z.JW(x.gnb(x),!1)
t.aC1(!0)},
sDz(d){if(d===this.w)return
this.w=d
this.a4F()},
ia(d,e){var x=this
if(C.d.jV(x.a,new A.ir3(x,e)).d==null)return
if(x.x!==e){x.x=e
x.y=E.eI}else if(x.y===E.eI)x.y=E.oG
else{x.x=null
x.y=E.eI}x.a4F()},
gAC(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.as
if(l!=null)return l
x=m.b
w=B.ar(m)
v=B.a([],w.m("p<mb.R>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,B.z)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.d.jV(m.a,new A.ir1(m,o)).d
u.toString
t=B.aw(y.o,y.e)
for(s=m.d,n=0;n<v.length;++n)t.a1(0,s.$1(v[n]),n)
C.d.ia(v,new A.ir2(m,u,m.y===E.eI?1:-1,t))}return m.as=B.pR(v,w.m("mb.R"))},
sbMj(d){var x=this,w=x.r,v=x.f
if(v==null)v=0
x.f=d
x.r=d==null?0:C.r.ib(w*v,d)
x.aC1(!0)},
giI(){var x=this.f
if(x==null||this.gAC().length===0)return 1
return C.r.ib(this.gAC().length+x-1,x)},
qX(d){var x=this,w=C.r.E(d,0,x.giI()-1)
if(w===x.r)return
x.r=w
x.R()},
got(){var x,w=this,v=w.f
if(v==null)return w.gAC()
x=w.r*v
if(x>=w.gAC().length)return E.iL
return C.d.jD(w.gAC(),x,C.r.E(x+v,0,w.gAC().length))},
UU(d){return this.z.k(0,this.d.$1(d))},
gbRJ(){var x,w,v,u,t=this,s=B.ar(t),r=s.m("p<mb.R>"),q=B.a([],r)
for(x=t.gAC(),w=x.length,v=0;v<w;++v){u=x[v]
if(t.UU(u))q.push(u)}r=B.a([],r)
for(x=t.e,w=x.length,v=0;v<x.length;x.length===w||(0,B.z)(x),++v){u=x[v]
if(t.UU(u)&&!C.d.k(q,u))r.push(u)}s=B.aF(q,s.m("mb.R"))
C.d.D(s,r)
return s},
gzH(){return this.z.a},
bOD(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.Q
if(e&&n!=null){x=B.a([],y.h)
for(w=q.gAC(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.d.dd(x,n)
s=C.d.dd(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.D(0,C.d.jD(x,r,(p?s:t)+1))
q.R()
return}}p=q.z
if(!p.aw(0,o))p.G(0,o)
q.Q=o
q.R()},
gqQ(){var x=this.got(),w=new B.aQ(x,this.gacM(),B.aK(x).m("aQ<1>")).gac(0)
if(w===0)return D.TN
return w===x.length?D.oc:D.C_},
AP(){var x,w,v,u,t=this,s=B.a([],y.h)
for(x=t.got(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,B.z)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gqQ()===D.oc)x.yD(s)
else x.D(0,s)
t.R()},
aC1(d){var x=this
x.as=null
x.r=d?C.r.E(x.r,0,x.giI()-1):0
x.R()},
a4F(){return this.aC1(!1)}}
var z=a.updateTypes(["~(y)","w(ab?)","~()"])
A.ir0.prototype={
$1(d){return d},
$S(){return this.a.m("ab(0)")}}
A.ir3.prototype={
$1(d){return d.a===this.b},
$S(){return B.ar(this.a).m("w(cT<mb.R>)")}}
A.ir1.prototype={
$1(d){return d.a===this.b},
$S(){return B.ar(this.a).m("w(cT<mb.R>)")}}
A.ir2.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=A.t3I(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.u(0,x.$1(d))
w.toString
x=u.u(0,x.$1(e))
x.toString
x=C.r.eP(w,x)
u=x}return u},
$S(){return B.ar(this.a).m("y(mb.R,mb.R)")}};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=A.mb.prototype,"grt","qX",0)
x(v,"gacM","UU",1)
w(v,"gDD","AP",2)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.ha,[A.k2,A.ake])
x(B.ab,[A.C5,A.cT])
w(A.mb,B.om)
x(B.db,[A.ir0,A.ir3,A.ir1])
w(A.ir2,B.dR)})()
B.cq(b.typeUniverse,JSON.parse('{"k2":{"as":[]},"ake":{"as":[]},"mb":{"X":[],"mb.R":"1"}}'))
var y={h:B.M("p<ab>"),k:B.M("p<k>"),o:B.M("ab"),e:B.M("y")};(function constants(){D.Nq=new A.k2(1,"removed")
D.h9=new A.k2(0,"added")
D.TN=new A.ake(0,"none")
D.C_=new A.ake(1,"some")
D.oc=new A.ake(2,"all")})()};
(a=>{a["KwYApbWRMcwTGnn4St1W729NBqM="]=a.current})($__dart_deferred_initializers__);