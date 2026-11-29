((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,A={
zR(d,e,f,g,h,i){var x=B.aF(h,i),w=g==null?new A.e8B(i):g
return new A.tC(d,e,w,x,f,C.ex,B.aG(y.K),$.W(),i.k("tC<0>"))},
kfF(d,e){return J.asA(d,e)},
tB(d,e,f,g,h,i,j,k,l){return new A.aCf(e,f,d,i,g,j,h,k,null,l.k("aCf<0>"))},
cR:function cR(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.$ti=h},
b3n:function b3n(d,e){this.a=d
this.b=e},
tC:function tC(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.d=f
_.e=g
_.f=h
_.r=0
_.w=""
_.x=null
_.y=i
_.z=j
_.as=_.Q=null
_.N$=0
_.R$=k
_.au$=_.av$=0
_.$ti=l},
e8B:function e8B(d){this.a=d},
e8E:function e8E(d,e){this.a=d
this.b=e},
e8C:function e8C(d,e){this.a=d
this.b=e},
e8D:function e8D(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
pn:function pn(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
aCf:function aCf(d,e,f,g,h,i,j,k,l,m){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.a=l
_.$ti=m},
Un:function Un(){},
aLl:function aLl(d,e){var _=this
_.d=d
_.e=0
_.c=_.a=null
_.$ti=e},
hch:function hch(){},
hck:function hck(d,e){this.a=d
this.b=e},
hcl:function hcl(d,e){this.a=d
this.b=e},
hcj:function hcj(d,e){this.a=d
this.b=e},
hci:function hci(d,e,f){this.a=d
this.b=e
this.c=f},
hco:function hco(d,e,f){this.a=d
this.b=e
this.c=f},
hcn:function hcn(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
hcm:function hcm(d,e,f){this.a=d
this.b=e
this.c=f},
hcp:function hcp(d,e){this.a=d
this.b=e},
tl(){return b.G.document.createElement("input")}},D,E,I,F,G,K
J=c[1]
B=c[0]
C=c[2]
H=c[388]
A=a.updateHolder(c[181],A)
D=c[353]
E=c[354]
I=c[414]
F=c[284]
G=c[296]
K=c[304]
A.cR.prototype={}
A.b3n.prototype={
a1(){return"RawDataTableSelection."+this.b}}
A.tC.prototype={
sNv(d){var x,w,v,u,t=this,s=B.aF(d,B.a4(t).c)
t.e=s
x=B.aG(y.K)
for(w=s.length,v=t.d,u=0;u<s.length;s.length===w||(0,B.F)(s),++u)x.I(0,v.$1(s[u]))
t.z.FK(x.gnT(x),!1)
t.abI(!0)},
sv3(d){if(d===this.w)return
this.w=d
this.Yk()},
iR(d,e){var x=this
if(C.e.mH(x.a,new A.e8E(x,e)).c==null)return
if(x.x!==e){x.x=e
x.y=C.ex}else if(x.y===C.ex)x.y=H.qG
else{x.x=null
x.y=C.ex}x.Yk()},
gyY(){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.as
if(l!=null)return l
x=m.b
w=B.a4(m)
v=B.a([],w.k("p<1>"))
for(u=m.e,t=u.length,s=x!=null,r=0;r<u.length;u.length===t||(0,B.F)(u),++r){q=u[r]
p=m.w
if(p.length===0||!s||x.$2(q,p))v.push(q)}o=m.x
if(o!=null){u=C.e.mH(m.a,new A.e8C(m,o)).c
u.toString
t=B.av(y.K,y.S)
for(s=m.d,n=0;n<v.length;++n)t.W(0,s.$1(v[n]),n)
C.e.iR(v,new A.e8D(m,u,m.y===C.ex?1:-1,t))}return m.as=B.pg(v,w.c)},
gk9(){var x=this.f
if(x==null||this.gyY().length===0)return 1
return C.p.jk(this.gyY().length+x-1,x)},
r9(d){var x=this,w=C.p.G(d,0,x.gk9()-1)
if(w===x.r)return
x.r=w
x.T()},
gnc(){var x,w=this,v=w.f
if(v==null)return w.gyY()
x=w.r*v
if(x>=w.gyY().length)return I.iB
return C.e.j_(w.gyY(),x,C.p.G(x+v,0,w.gyY().length))},
c44(d){return this.z.m(0,this.d.$1(d))},
caf(d,e){var x,w,v,u,t,s,r,q=this,p=q.d,o=p.$1(d),n=q.Q
if(e&&n!=null){x=B.a([],y.f)
for(w=q.gyY(),v=w.length,u=0;u<v;++u)x.push(p.$1(w[u]))
t=C.e.fB(x,n)
s=C.e.fB(x,o)
if(t>=0&&s>=0){p=t<s
r=p?t:s
q.z.C(0,C.e.j_(x,r,(p?s:t)+1))
q.T()
return}}p=q.z
if(!p.ao(0,o))p.I(0,o)
q.Q=o
q.T()},
gpc(){var x=this.gnc(),w=new B.aQ(x,this.ga5C(),B.aE(x).k("aQ<1>")).gab(0)
if(w===0)return D.a0Z
return w===x.length?D.lR:D.Bf},
zy(){var x,w,v,u,t=this,s=B.a([],y.f)
for(x=t.gnc(),w=x.length,v=t.d,u=0;u<x.length;x.length===w||(0,B.F)(x),++u)s.push(v.$1(x[u]))
x=t.z
if(t.gpc()===D.lR)x.v5(s)
else x.C(0,s)
t.T()},
abI(d){var x=this
x.as=null
x.r=d?C.p.G(x.r,0,x.gk9()-1):0
x.T()},
Yk(){return this.abI(!1)}}
A.pn.prototype={}
A.aCf.prototype={
p(){return new A.aLl(B.a([],y.J),this.$ti.k("aLl<1>"))}}
A.Un.prototype={}
A.aLl.prototype={
ar(){this.aC()
this.a.c.ah(this.gabH())},
ai(d){var x,w,v=this
v.am(d)
x=d.c
if(x!==v.a.c){w=v.gabH()
x.V(w)
v.a.c.ah(w)}},
l(){var x,w,v,u,t,s=this
s.a.c.V(s.gabH())
for(x=s.d,w=x.length,v=0;v<x.length;x.length===w||(0,B.F)(x),++v){u=x[v]
t=u.ax
if(t!=null)t.an()
u.d0()}s.L()},
Yk(){return this.n(new A.hch())},
bPp(d){var x,w,v,u,t=this
for(x=t.d;w=x.length,w<d;)x.push(B.bC(!0,"RawDataTable row "+w,!0,!0,null,null,!1))
while(x.length>d){w=x.pop()
v=w.ax
if(v!=null)v.an()
w.d0()}if(t.e>=d)t.e=d===0?0:d-1
for(u=0;u<x.length;++u){w=x[u]
v=u!==t.e
if(v!==w.a){w.a=v
v=w.w
if(v!=null){v.wH()
v.d.I(0,w)}}}},
Yl(d){var x,w=this.d,v=w.length
if(v===0)return
x=C.p.G(d,0,v-1)
this.n(new A.hck(this,x))
w[x].bI()},
azH(d,e,f){var x,w,v
this.n(new A.hcl(this,e))
x=this.a
if(x.w){x=x.c
if(f==null){w=$.eQ.fD$
w===$&&B.m()
w=w.a
v=B.a4(w).k("bg<2>")
w=new B.bg(w,v).m(0,C.kU)||new B.bg(w,v).m(0,C.ll)}else w=f
x.caf(d,w)}},
azG(d,e){return this.azH(d,e,null)},
bjV(d,e){var x,w,v,u,t=this
if(!(e instanceof B.dJ)&&!(e instanceof B.hl))return C.aj
x=e.b
w=t.a.c.gnc()
if(x.i(0,C.bw))t.Yl(t.e+1)
else if(x.i(0,C.bJ))t.Yl(t.e-1)
else if(x.i(0,C.cS))t.Yl(0)
else if(x.i(0,C.d0))t.Yl(t.d.length-1)
else{if(x.i(0,C.fY)){v=$.eQ.fD$
v===$&&B.m()
v=v.a
u=B.a4(v).k("bg<2>")
v=(new B.bg(v,u).m(0,C.kU)||new B.bg(v,u).m(0,C.ll))&&t.a.w&&t.e<w.length}else v=!1
if(v){v=t.e
t.azH(w[v],v,!0)}else return C.aj}return C.aP},
bwm(d,e){var x=null,w=this.a,v=w.c,u=e.a===v.x?v.y:x
if(e.c==null)return B.B(x,x,x,w.d.$4(d,e,x,C.A),!0,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.l,x)
if(u==null)w=x
else{w=w.y
if(w==null){w=B.V(d,K.J,y.r)
w=(w==null?C.I:w).gaUA()}w=w.$1(u)}return new B.cl(B.B(x,x,x,F.bH(x,!1,new A.hci(this,e,u),!0,x,x,!0,x,!0,x,x,!1,!1,x,!1,!0,C.t,!1,x,x,x,new A.hcj(v,e),x,!1,x,e.b,x,w,x,x,!1,x),!1,x,x,x,x,x,!1,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.l,x),x)},
bKo(d,e,f){var x,w=this,v=null,u=w.a.c,t=u.z.m(0,u.d.$1(e)),s=w.a,r=w.d[f]
s=s.w
x=s?t:v
s=s?t:v
return F.bH(v,!1,new A.hcn(w,e,f,t,u),!1,s,v,!0,v,!1,v,r,!1,!1,new B.au(e,y.x),!1,!0,C.t,!1,v,v,v,new A.hco(w,e,f),v,t,v,v,x,v,v,v,!1,v)},
h(d){var x,w,v,u,t,s,r=this,q=null,p=r.a.c,o=p.gnc()
r.bPp(o.length)
x=y.p
w=B.a([],x)
for(v=p.a,u=v.length,t=0;t<v.length;v.length===u||(0,B.F)(v),++t)w.push(r.bwm(d,v[t]))
v=r.a.r.$2(d,w)
if(v==null){v=B.a([],x)
for(u=w.length,t=0;t<w.length;w.length===u||(0,B.F)(w),++t)v.push(new G.bk(1,C.ab,w[t],q))
w=G.y(v,C.h,q,C.b,C.j,0,q,q)}else w=v
v=B.bD([D.dW2,new B.dC(new A.hcp(r,p),new B.cC(B.a([],y.k),y.j),y.u)],y.n,y.V)
u=B.a([],x)
for(s=0;s<o.length;++s)u.push(r.bKo(d,o[s],s))
return B.i(B.a([w,B.oA(B.n1(v,B.di(!1,!1,B.j6(B.i(u,C.m,q,C.b,C.f,0,C.d),q,q),q,q,q,q,!1,q,q,q,r.gbjU(),q,!0)),q,!1,D.d6T)],x),C.m,q,C.b,C.f,0,C.d)}}
var z=a.updateTypes(["~()","~(v)","x(a0?)","ei(bJ,dD)","~(Un)"])
A.e8B.prototype={
$1(d){return d},
$S(){return this.a.k("a0(0)")}}
A.e8E.prototype={
$1(d){return d.a===this.b},
$S(){return B.a4(this.a).k("x(cR<1>)")}}
A.e8C.prototype={
$1(d){return d.a===this.b},
$S(){return B.a4(this.a).k("x(cR<1>)")}}
A.e8D.prototype={
$2(d,e){var x,w,v=this,u=v.b,t=A.kfF(u.$1(d),u.$1(e))*v.c
if(t!==0)u=t
else{u=v.d
x=v.a.d
w=u.t(0,x.$1(d))
w.toString
x=u.t(0,x.$1(e))
x.toString
x=C.p.eu(w,x)
u=x}return u},
$S(){return B.a4(this.a).k("v(1,1)")}}
A.hch.prototype={
$0(){},
$S:0}
A.hck.prototype={
$0(){return this.a.e=this.b},
$S:0}
A.hcl.prototype={
$0(){return this.a.e=this.b},
$S:0}
A.hcj.prototype={
$0(){return this.a.iR(0,this.b.a)},
$S:0}
A.hci.prototype={
$3(d,e,f){return this.a.a.d.$4(d,this.b,this.c,e)},
$S:29}
A.hco.prototype={
$0(){return this.a.azG(this.b,this.c)},
$S:0}
A.hcn.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=this,p=q.a,o=p.a
o.toString
x=q.b
w=q.c
v=B.a([],y.p)
for(u=q.e.a,t=u.length,s=0;s<u.length;u.length===t||(0,B.F)(u),++s){r=u[s]
v.push(p.a.e.$3(d,x,r))}return o.f.$3(d,new A.pn(x,w,q.d,e,new A.hcm(p,x,w)),v)},
$S:29}
A.hcm.prototype={
$0(){return this.a.azG(this.b,this.c)},
$S:0}
A.hcp.prototype={
$1(d){return this.a.a.w?this.b.zy():null},
$S:z+4};(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u,v=a._instance_2u
var u
x(u=A.tC.prototype,"gJ1","r9",1)
x(u,"ga5C","c44",2)
w(u,"gBM","zy",0)
w(u=A.aLl.prototype,"gabH","Yk",0)
v(u,"gbjU","bjV",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a0,[A.cR,A.pn])
w(A.b3n,B.ez)
w(A.tC,B.kr)
x(B.ck,[A.e8B,A.e8E,A.e8C,A.hci,A.hcn,A.hcp])
w(A.e8D,B.d8)
w(A.aCf,B.k)
w(A.Un,B.bG)
w(A.aLl,B.l)
x(B.d9,[A.hch,A.hck,A.hcl,A.hcj,A.hco,A.hcm])})()
B.bP(b.typeUniverse,JSON.parse('{"aCf":{"k":[],"b":[]},"Un":{"bG":[]},"tC":{"a1":[]},"aLl":{"l":["aCf<1>"]}}'))
B.jh(b.typeUniverse,JSON.parse('{"pn":1}'))
var y=(function rtii(){var x=B.G
return{V:x("cA<bG>"),u:x("dC<Un>"),J:x("p<bJ>"),f:x("p<a0>"),p:x("p<b>"),k:x("p<~(cA<bG>)>"),K:x("a0"),j:x("cC<~(cA<bG>)>"),r:x("dN"),n:x("jW"),x:x("au<a0?>"),S:x("v")}})();(function constants(){var x=a.makeConstList
D.jF=x(["Field notes","Reading list","Trip plan"],B.G("p<n>"))
D.jG=x([E.aE6,E.Qs,E.aE9],B.G("p<+(n,v)>"))
D.a5e=new A.Un()
D.d6T=new B.cy([C.R1,D.a5e,C.a24,D.a5e],B.G("cy<fa,bG>"))
D.a0Z=new A.b3n(0,"none")
D.Bf=new A.b3n(1,"some")
D.lR=new A.b3n(2,"all")
D.jP=new B.ah("A Field Guide",null,null,null,null,null,null,null,null,null,null,null,null,null,null)
D.jR=new B.ah("Drafts folder",null,null,null,null,null,null,null,null,null,null,null,null,null,null)
D.jS=new B.ah("Borrow a book for up to three weeks.",null,null,null,C.a6,null,null,null,null,null,null,null,null,null,null)
D.e6=new B.ah("Planning notes",null,null,null,null,null,null,null,null,null,null,null,null,null,null)
D.dW2=B.d_("Un")})()};
(a=>{a["2fK/Vct/OMx7SuP/cBNbvT9lMtM="]=a.current})($__dart_deferred_initializers__);