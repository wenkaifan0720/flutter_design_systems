((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
Cm(d,e,f,g,h,i){return new A.c4S(i,h,d,f,g,e,null)},
c4S:function c4S(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
a7N:function a7N(d,e,f){this.ef$=d
this.ar$=e
this.a=f},
cqP:function cqP(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.O=d
_.a2=e
_.X=f
_.al=g
_.az=h
_.aO=i
_.aQ=null
_.cU$=j
_.ac$=k
_.bQ$=l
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
pUI:function pUI(){},
pV8:function pV8(){},
pUJ:function pUJ(){},
pUK:function pUK(d){this.a=d},
pV_:function pV_(d,e){this.a=d
this.b=e},
pVb:function pVb(){},
pUZ:function pUZ(d){this.a=d},
pUY:function pUY(d){this.a=d},
pUP:function pUP(){},
pUQ:function pUQ(){},
pUR:function pUR(d,e){this.a=d
this.b=e},
idc:function idc(){},
idf:function idf(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[464]
A=a.updateHolder(c[363],A)
A.c4S.prototype={
aI(d){var x=this,w=null,v=d.k(y.n).w,u=new B.as(w,y.F)
u.ap(w,y.d)
u=new A.cqP(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b2(),u)
u.aH()
return u},
b_(d,e){var x=this
y.r.a(e)
e.sul(x.e)
e.sb8K(x.f)
e.skd(x.r)
e.sPt(x.w)
e.aO=x.x
e.scX(d.k(y.n).w)}}
A.a7N.prototype={}
A.cqP.prototype={
sul(d){if(d===this.O)return
this.O=d
this.aq()},
sb8K(d){if(d===this.a2)return
this.a2=d
this.aq()},
skd(d){if(d===this.X)return
this.X=d
this.aq()},
sPt(d){if(d===this.al)return
this.al=d
this.aq()},
scX(d){if(d===this.az)return
this.az=d
this.aq()},
ff(d){if(!(d.b instanceof A.a7N))d.b=new A.a7N(null,null,C.P)},
gaV7(){var x,w,v,u,t,s,r=this.fV(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.w)(r),++v){t=r[v]
s=C.aA.e0(t.dy,1/0,t.gaM())
x+=s
w=Math.max(w,s)}q=this.al?w*u:x
return q+this.O*Math.max(0,u-1)},
gbmJ(){return C.d.aU(this.fV(),0,new A.pUI())},
bf(d){return C.d.aU(this.fV(),0,new A.pV8())},
b6(d){return this.gaV7()},
b0(d){return this.bfI(d)},
aY(d){return this.bfI(d)},
bfI(d){var x,w,v=this,u=v.fV()
if(u.length===0)return 0
if(v.gaV7()<=d)return C.d.aU(u,0,new A.pUJ())
x=C.d.aU(u,0,new A.pUK(isFinite(d)?d:v.gbmJ()))
w=u.length
return x+v.a2*Math.max(0,w-1)},
f1(d){return this.w_(d)},
c6(d){return this.crX(d,!0)},
hT(d,e){var x={}
x.a=null
this.aHS(d,!0,new A.pV_(x,e))
return x.a},
bB(){this.fy=this.aHS(y.a.a(B.X.prototype.ga8.call(this)),!1,new A.pVb())},
aHS(b0,b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8=this,a9=a8.fV()
if(a9.length===0)return new B.F(B.al(0,b0.a,b0.b),B.al(0,b0.c,b0.d))
x=b0.b
w=a8.gaV7()
v=w>x+1e-10
u=new A.pUZ(b1)
t=a8.az===C.I
s=!v
if(s){r=isFinite(x)?x:w
if(a8.al){q=a9.length
p=(r-a8.O*Math.max(0,q-1))/q}else p=null
o=new A.pUY(p)
q=B.a([],y.A)
for(n=a9.length,m=0;m<a9.length;a9.length===n||(0,B.w)(a9),++m){l=a9[m]
q.push(u.$2(l,o.$1(l)))}k=b0.aS(new B.F(r,C.d.aU(q,0,new A.pUP())))
if(b2!=null){n=C.d.aU(q,0,new A.pUQ())
j=a9.length
i=a8.O
h=j-1
g=k.a
f=Math.max(0,g-(n+i*Math.max(0,h)))
if(p!=null)e=new B.r(0,i)
else{switch(a8.X.a){case 0:n=new B.r(0,i)
break
case 1:n=new B.r(f,i)
break
case 2:n=new B.r(f/2,i)
break
case 3:n=j>1?new B.r(0,i+f/h):new B.r(0,i)
break
case 4:n=f/j
n=new B.r(n/2,i+n)
break
case 5:n=f/(j+1)
n=new B.r(n,i+n)
break
default:n=null}e=n}d=e.a
a0=e.b
for(n=D.U(a9,0,y.g),j=J.P(n.a),n=n.b,i=new D.W(j,n),h=k.b,a1=d;i.A();){a2=i.c
a2=a2>=0?new B.r(n+a2,j.gD()):B.N(B.T())
l=a2.b
a3=q[a2.a]
a2=o.$1(l)
a4=t?g-a1-a3.a:a1
b2.$3(l,a2,new B.p(a4,(h-a3.b)/2))
a1+=a3.a+a0}}}else{r=isFinite(x)?x:a8.gbmJ()
a5=B.dY(null,r)
for(q=B.aH(a9).m("cS<1>"),n=new B.cS(a9,q),n=new B.bO(n,n.gah(0),q.m("bO<bV.E>")),j=b2==null,q=q.m("bV.E"),a6=0;n.A();){i=n.d
if(i==null)i=q.a(i)
a3=u.$2(i,a5)
if(!j)b2.$3(i,a5,new B.p(0,a6))
a6+=a3.b+a8.a2}k=b0.aS(new B.F(r,a6-a8.a2))}if(!b1&&a8.aQ!==v){q=a8.aQ
a8.aQ=v
a7=a8.aO
if(a7!=null)s=!s||q!=null
else s=!1
if(s)$.dK.X$.push(new A.pUR(a7,v))}return k},
crX(d,e){return this.aHS(d,e,null)},
J(d,e){return this.iv(d,e)},
cD(d,e){return this.iX(d,e)}}
A.idc.prototype={
aT(d){var x,w,v
this.dR(d)
x=this.ac$
for(w=y.o;x!=null;){x.aT(d)
v=x.b
v.toString
x=w.a(v).ar$}},
aG(){var x,w,v
this.dS()
x=this.ac$
for(w=y.o;x!=null;){x.aG()
v=x.b
v.toString
x=w.a(v).ar$}}}
A.idf.prototype={}
var z=a.updateTypes(["o(o)"])
A.pUI.prototype={
$2(d,e){return Math.max(d,e.a3(C.aA,1/0,e.gaM()))},
$S:43}
A.pV8.prototype={
$2(d,e){return Math.max(d,e.a3(C.aZ,1/0,e.gb5()))},
$S:43}
A.pUJ.prototype={
$2(d,e){return Math.max(d,e.a3(C.bm,1/0,e.gbd()))},
$S:43}
A.pUK.prototype={
$2(d,e){return d+e.a3(C.bm,this.a,e.gbd())},
$S:43}
A.pV_.prototype={
$3(d,e,f){var x,w,v=d.iJ(e,this.b)
if(v==null)return
x=this.a
w=x.a
if(w==null)w=1/0
x.a=Math.min(w,v+f.b)},
$S:917}
A.pVb.prototype={
$3(d,e,f){var x=d.b
x.toString
return y.o.a(x).a=f},
$S:917}
A.pUZ.prototype={
$2(d,e){var x
if(this.a)x=d.a3(C.aG,e,d.gbZ())
else{d.by(e,!0)
x=d.gI()}return x},
$S:38}
A.pUY.prototype={
$1(d){var x=this.a
return x!=null?B.dY(null,x):new B.C(0,d.a3(C.aA,1/0,d.gaM()),0,1/0)},
$S:519}
A.pUP.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:199}
A.pUQ.prototype={
$2(d,e){return d+e.a},
$S:199}
A.pUR.prototype={
$1(d){return this.a.$1(this.b)},
$S:2};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.cqP.prototype,"gb5","bf",0)
x(w,"gaM","b6",0)
x(w,"gbp","b0",0)
x(w,"gbd","aY",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.c4S,B.dW)
v(A.a7N,B.eE)
v(A.idc,B.G)
v(A.idf,A.idc)
v(A.cqP,A.idf)
u(B.ep,[A.pUI,A.pV8,A.pUJ,A.pUK,A.pUZ,A.pUP,A.pUQ])
u(B.ds,[A.pV_,A.pVb,A.pUY,A.pUR])
x(A.idc,B.aI)
w(A.idf,B.bI)})()
B.cL(b.typeUniverse,JSON.parse('{"c4S":{"dW":[],"aO":[],"b":[]},"a7N":{"eE":["G"],"eu":[],"hn":["G"],"fQ":[]},"cqP":{"bI":["G","a7N"],"G":[],"aI":["G","a7N"],"X":[],"aP":[],"aI.1":"a7N","bI.1":"a7N","bI.0":"G","aI.0":"G"}}'))
var y={a:B.O("C"),d:B.O("cx"),n:B.O("eB"),A:B.O("n<F>"),F:B.O("as<cx>"),g:B.O("G"),o:B.O("a7N"),r:B.O("cqP")}};
(a=>{a["x3O8v0QehoRg73xxzPq1iSR0Ztk="]=a.current})($__dart_deferred_initializers__);