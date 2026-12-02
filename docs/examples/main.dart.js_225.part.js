((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
wv(d,e,f,g,h,i){return new A.cbI(i,h,d,f,g,e,null)},
cbI:function cbI(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
N2:function N2(d,e,f){this.dq$=d
this.ac$=e
this.a=f},
aV0:function aV0(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.E=d
_.Y=e
_.a5=f
_.ad=g
_.aj=h
_.aF=i
_.aC=null
_.cn$=j
_.a3$=k
_.bw$=l
_.dy=m
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=n
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
hNe:function hNe(){},
hND:function hND(){},
hNf:function hNf(){},
hNg:function hNg(d){this.a=d},
hNu:function hNu(d){this.a=d},
hNl:function hNl(){},
hNm:function hNm(){},
hNn:function hNn(d,e){this.a=d
this.b=e},
dm3:function dm3(){},
dm6:function dm6(){}},D
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[258],A)
D=c[313]
A.cbI.prototype={
aI(d){var x=this,w=new A.aV0(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.b9(),B.aT())
w.aH()
return w},
aW(d,e){var x=this
y.r.a(e)
e.snE(x.e)
e.sauW(x.f)
e.si0(x.r)
e.sWS(x.w)
e.aF=x.x
e.sbO(d.q(y.n).w)}}
A.N2.prototype={}
A.aV0.prototype={
snE(d){if(d===this.E)return
this.E=d
this.ae()},
sauW(d){if(d===this.Y)return
this.Y=d
this.ae()},
si0(d){if(d===this.a5)return
this.a5=d
this.ae()},
sWS(d){if(d===this.ad)return
this.ad=d
this.ae()},
sbO(d){if(d===this.aj)return
this.aj=d
this.ae()},
eW(d){if(!(d.b instanceof A.N2))d.b=new A.N2(null,null,C.N)},
galB(){var x,w,v,u,t,s,r=this.ig(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.J)(r),++v){t=r[v]
s=C.ao.du(t.dy,1/0,t.gaG())
x+=s
w=Math.max(w,s)}q=this.ad?w*u:x
return q+this.E*Math.max(0,u-1)},
gaDG(){return C.d.b4(this.ig(),0,new A.hNe())},
b3(d){return C.d.b4(this.ig(),0,new A.hND())},
aV(d){return this.galB()},
aS(d){return this.aA3(d)},
aX(d){return this.aA3(d)},
aA3(d){var x,w,v=this,u=v.ig()
if(u.length===0)return 0
if(v.galB()<=d)return C.d.b4(u,0,new A.hNf())
x=C.d.b4(u,0,new A.hNg(isFinite(d)?d:v.gaDG()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
iA(d){return this.tT(d)},
ca(d){return this.aA4(d,!0)},
bE(){this.fy=this.aA4(y.a.a(B.M.prototype.ga4.call(this)),!1)},
aA4(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.ig()
if(b1.length===0)return new B.z(B.ae(0,b2.a,b2.b),B.ae(0,b2.c,b2.d))
x=b2.b
w=a9.galB()
v=w>x+1e-10
u=new A.hNu(b3)
t=a9.aj===C.J
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ad){q=b1.length
p=(r-a9.E*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.J)(b1),++m){l=b1[m]
if(n)k=B.df(b0,p)
else{j=C.ao.du(l.dy,1/0,l.gaG())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aJ(new B.z(r,C.d.b4(q,0,new A.hNl())))
if(!b3){o=C.d.b4(q,0,new A.hNm())
k=b1.length
h=a9.E
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.B(0,h)
else{switch(a9.a5.a){case 0:o=new B.B(0,h)
break
case 1:o=new B.B(e,h)
break
case 2:o=new B.B(e/2,h)
break
case 3:o=k>1?new B.B(0,h+e/g):new B.B(0,h)
break
case 4:o=e/k
o=new B.B(o/2,h+o)
break
case 5:o=e/(k+1)
o=new B.B(o,h+o)
break
default:o=b0}d=o}a0=d.a
a1=d.b
for(o=D.ag(b1,0,y.g),n=J.a0(o.a),o=o.b,k=new D.ad(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.B(o+a3,n.gM()):B.O(B.a9())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.r(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaDG()
a6=B.df(b0,r)
for(q=B.aI(b1).k("d2<1>"),o=new B.d2(b1,q),o=new B.cT(o,o.gag(0),q.k("cT<cg.E>")),n=!b3,q=q.k("cg.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.r(0,a7)}a7+=a4.b+a9.Y}i=b2.aJ(new B.z(r,a7-a9.Y))}if(!b3&&a9.aC!==v){q=a9.aC
a9.aC=v
a8=a9.aF
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.e4.ok$.push(new A.hNn(a8,v))}return i},
U(d,e){return this.hT(d,e)},
d4(d,e){return this.i1(d,e)}}
A.dm3.prototype={
aR(d){var x,w,v
this.dK(d)
x=this.a3$
for(w=y.o;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ac$}},
aw(){var x,w,v
this.dJ()
x=this.a3$
for(w=y.o;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ac$}}}
A.dm6.prototype={}
var z=a.updateTypes(["q(q)"])
A.hNe.prototype={
$2(d,e){return Math.max(d,e.a8(C.ao,1/0,e.gaG()))},
$S:29}
A.hND.prototype={
$2(d,e){return Math.max(d,e.a8(C.b_,1/0,e.gbe()))},
$S:29}
A.hNf.prototype={
$2(d,e){return Math.max(d,e.a8(C.b8,1/0,e.gbh()))},
$S:29}
A.hNg.prototype={
$2(d,e){return d+e.a8(C.b8,this.a,e.gbh())},
$S:29}
A.hNu.prototype={
$2(d,e){var x
if(this.a)x=d.a8(C.aF,e,d.gcr())
else{d.bz(e,!0)
x=d.gJ()}return x},
$S:44}
A.hNl.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:176}
A.hNm.prototype={
$2(d,e){return d+e.a},
$S:176}
A.hNn.prototype={
$1(d){return this.a.$1(this.b)},
$S:5};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aV0.prototype,"gbe","b3",0)
x(w,"gaG","aV",0)
x(w,"gbq","aS",0)
x(w,"gbh","aX",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.cbI,B.dp)
v(A.N2,B.dD)
v(A.dm3,B.C)
v(A.dm6,A.dm3)
v(A.aV0,A.dm6)
u(B.dq,[A.hNe,A.hND,A.hNf,A.hNg,A.hNu,A.hNl,A.hNm])
v(A.hNn,B.cO)
x(A.dm3,B.as)
w(A.dm6,B.bj)})()
B.ck(b.typeUniverse,JSON.parse('{"N2":{"dD":["C"],"dP":[],"eW":["C"],"eq":[]},"cbI":{"dp":[],"aY":[],"b":[]},"aV0":{"bj":["C","N2"],"C":[],"as":["C","N2"],"M":[],"b_":[],"as.1":"N2","bj.1":"N2","bj.0":"C","as.0":"C"}}'))
var y={a:B.H("E"),n:B.H("dJ"),A:B.H("o<z>"),g:B.H("C"),o:B.H("N2"),r:B.H("aV0")}};
(a=>{a["M9ty+4phbM5FimfwjcdCK0MxGV0="]=a.current})($__dart_deferred_initializers__);