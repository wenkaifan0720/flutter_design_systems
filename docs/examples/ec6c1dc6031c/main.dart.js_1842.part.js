((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,B,E,A={
ddC(d,e,f,g,h,i,j,k,l){return new A.Jy(i,d,h,e,k,f,l,j,g,null)},
Hi:function Hi(d,e,f){this.a=d
this.b=e
this.c=f},
ddB:function ddB(d,e){this.a=d
this.b=e},
P_:function P_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},
hyT:function hyT(d,e){this.a=d
this.b=e},
Jx:function Jx(d,e,f){this.a=d
this.b=e
this.d=f},
aKv:function aKv(d,e){this.a=d
this.b=e},
M9:function M9(d,e,f){this.a=d
this.b=e
this.c=f},
Ma:function Ma(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
Jy:function Jy(d,e,f,g,h,i,j,k,l,m){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.Q=l
_.a=m},
hyU:function hyU(d,e){this.a=d
this.b=e},
hyV:function hyV(){},
hyW:function hyW(d,e){this.a=d
this.b=e},
hyX:function hyX(d,e){this.a=d
this.b=e},
hyY:function hyY(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hyZ:function hyZ(d,e){this.a=d
this.b=e},
hz_:function hz_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,F,G,H
J=c[1]
C=c[0]
B=c[2]
E=c[389]
A=a.updateHolder(c[166],A)
D=c[1422]
F=c[363]
G=c[392]
H=c[386]
A.Hi.prototype={
j(d,e){if(e==null)return!1
return e instanceof A.Hi&&e.a===this.a&&e.b===this.b&&e.c===this.c},
ga8(d){return C.aM(this.a,this.b,this.c,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
A.ddB.prototype={
a9(){return"RawPageWindowShape."+this.b}}
A.P_.prototype={
alP(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.edX
x=B.q.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.b5a
s=t&&e<=2*v+2*w+3
r=C.eJ(e+2,s,!1,y.e)
q=new A.hyT(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.FJ?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.l)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new A.Hi(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new A.Hi(u,u,!1):new A.Hi(u,l-1,!0))
k=l+1
m=k}return n},
j(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof A.P_)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.I(e.e,w.e)
return x},
ga8(d){var x=this
return C.aM(x.a,x.b,x.c,!0,x.e,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
A.Jx.prototype={}
A.aKv.prototype={
a9(){return"RawPageStep."+this.b}}
A.M9.prototype={}
A.Ma.prototype={}
A.Jy.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=F.W(d),j=m.e,i=new A.hyU(m,k),h=m.c,g=m.x.alP(h,m.d),f=y.u,e=C.a([],f)
for(x=J.S(g),w=y.q,v=m.Q,u=m.f,t=y.k;x.B();){s=x.gF()
r=s.c
q=s.a
p=""+q
if(r)e.push(new E.bZ(new C.a_(!0,u.$2(d,new A.Jx(s,!1,C.an(t))),l),new E.ax("gap "+p,w)))
else{r=q===h
q=i.$1(q)
o=r?new A.hyV():new A.hyW(j,s)
e.push(new F.dY(new A.hyX(m,s),l,o,l,l,r,!1,l,l,!1,v,B.r,l,l,l,l,q,l,l,G.ag,r,l,!1,l,!0,!0,!0,new E.ax("page "+p,w)))}}h=new A.hyY(m,k,!0,j)
x=h.$1(D.Q0)
h=h.$1(D.aiT)
n=m.w.$2(d,new A.Ma(e,g,x,h))
if(n==null){f=C.a([],f)
if(x!=null)f.push(x)
B.d.D(f,e)
if(h!=null)f.push(h)
n=H.E(f,B.i,l,B.b,B.f,0,l,l)}h=m.y
if(h==null)return n
return C.J(l,l,l,n,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,h,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,B.fcj,l,l,l,l,l,l,l,l,l,l,B.n,l)}}
var z=a.updateTypes(["b?(aKv)"])
A.hyT.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:321}
A.hyU.prototype={
$1(d){return this.b.ig(d+1,this.a.d)},
$S:22}
A.hyV.prototype={
$0(){},
$S:0}
A.hyW.prototype={
$0(){return this.a.$1(this.b.a)},
$S:0}
A.hyX.prototype={
$3(d,e,f){var x=this.b,w=this.a
return w.f.$2(d,new A.Jx(x,x.a===w.c,e))},
$S:13}
A.hyY.prototype={
$1(d){var x=this,w=null,v=x.a,u=d===D.Q0,t=v.c,s=u?t-1:t+1,r=s>=0&&s<v.d
t=x.b
u=u?t.gdH():t.gdl()
t=x.c&&r?new A.hyZ(x.d,s):w
return F.by(w,!1,new A.hz_(v.r,d,r,s),w,w,!0,w,!0,w,w,!1,new E.ax(d,y.g),!0,B.r,!1,v.Q,w,w,t,w,G.ag,!1,w,u,w,w,w,w)},
$S:z+0}
A.hyZ.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.hz_.prototype={
$3(d,e,f){var x=this,w=x.c?x.d:null
return x.a.$2(d,new A.M9(x.b,w,e))},
$S:13};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a8,[A.Hi,A.P_,A.Jx,A.M9,A.Ma])
x(C.fY,[A.ddB,A.aKv])
w(A.hyT,C.dX)
w(A.Jy,C.i)
x(C.d7,[A.hyU,A.hyX,A.hyY,A.hz_])
x(C.dZ,[A.hyV,A.hyW,A.hyZ])})()
C.cw(b.typeUniverse,JSON.parse('{"Jy":{"i":[],"b":[]}}'))
var y={l:C.M("o<Hi>"),u:C.M("o<b>"),g:C.M("ax<aKv>"),q:C.M("ax<m>"),k:C.M("a0"),e:C.M("z")};(function constants(){var x=a.makeConstList
D.FJ=new A.ddB(2,"stable")
D.a2Q=new A.P_(1,1,D.FJ,null)
D.edX=x([],y.l)
D.Q0=new A.aKv(0,"previous")
D.aiT=new A.aKv(1,"next")
D.b5a=new A.ddB(0,"compact")})()};
(a=>{a["pJaizKf116XUb6lrRL3gHPohqiw="]=a.current})($__dart_deferred_initializers__);