((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,B,E,A={
dcd(d,e,f,g,h,i,j,k,l){return new A.Jq(i,d,h,e,k,f,l,j,g,null)},
Hb:function Hb(d,e,f){this.a=d
this.b=e
this.c=f},
dcc:function dcc(d,e){this.a=d
this.b=e},
OL:function OL(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},
hx6:function hx6(d,e){this.a=d
this.b=e},
Jp:function Jp(d,e,f){this.a=d
this.b=e
this.d=f},
aJN:function aJN(d,e){this.a=d
this.b=e},
LY:function LY(d,e,f){this.a=d
this.b=e
this.c=f},
LZ:function LZ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
Jq:function Jq(d,e,f,g,h,i,j,k,l,m){var _=this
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
hx7:function hx7(d,e){this.a=d
this.b=e},
hx8:function hx8(){},
hx9:function hx9(d,e){this.a=d
this.b=e},
hxa:function hxa(d,e){this.a=d
this.b=e},
hxb:function hxb(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hxc:function hxc(d,e){this.a=d
this.b=e},
hxd:function hxd(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,F,G,H
J=c[1]
C=c[0]
B=c[2]
E=c[389]
A=a.updateHolder(c[166],A)
D=c[1416]
F=c[363]
G=c[392]
H=c[386]
A.Hb.prototype={
j(d,e){if(e==null)return!1
return e instanceof A.Hb&&e.a===this.a&&e.b===this.b&&e.c===this.c},
ga8(d){return C.aM(this.a,this.b,this.c,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
A.dcc.prototype={
a9(){return"RawPageWindowShape."+this.b}}
A.OL.prototype={
alr(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.eda
x=B.q.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.b4I
s=t&&e<=2*v+2*w+3
r=C.eJ(e+2,s,!1,y.e)
q=new A.hx6(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.Fu?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.l)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new A.Hb(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new A.Hb(u,u,!1):new A.Hb(u,l-1,!0))
k=l+1
m=k}return n},
j(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof A.OL)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.H(e.e,w.e)
return x},
ga8(d){var x=this
return C.aM(x.a,x.b,x.c,!0,x.e,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
A.Jp.prototype={}
A.aJN.prototype={
a9(){return"RawPageStep."+this.b}}
A.LY.prototype={}
A.LZ.prototype={}
A.Jq.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=F.W(d),j=m.e,i=new A.hx7(m,k),h=m.c,g=m.x.alr(h,m.d),f=y.u,e=C.a([],f)
for(x=J.S(g),w=y.q,v=m.Q,u=m.f,t=y.k;x.B();){s=x.gF()
r=s.c
q=s.a
p=""+q
if(r)e.push(new E.c_(new C.a_(!0,u.$2(d,new A.Jp(s,!1,C.am(t))),l),new E.ax("gap "+p,w)))
else{r=q===h
q=i.$1(q)
o=r?new A.hx8():new A.hx9(j,s)
e.push(new F.dY(new A.hxa(m,s),l,o,l,l,r,!1,l,l,!1,v,B.r,l,l,l,l,q,l,l,G.af,r,l,!1,l,!0,!0,!0,new E.ax("page "+p,w)))}}h=new A.hxb(m,k,!0,j)
x=h.$1(D.PN)
h=h.$1(D.aiw)
n=m.w.$2(d,new A.LZ(e,g,x,h))
if(n==null){f=C.a([],f)
if(x!=null)f.push(x)
B.d.D(f,e)
if(h!=null)f.push(h)
n=H.E(f,B.i,l,B.b,B.f,0,l,l)}h=m.y
if(h==null)return n
return C.J(l,l,l,n,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,h,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,B.fbb,l,l,l,l,l,l,l,l,l,l,B.n,l)}}
var z=a.updateTypes(["b?(aJN)"])
A.hx6.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:336}
A.hx7.prototype={
$1(d){return this.b.ic(d+1,this.a.d)},
$S:21}
A.hx8.prototype={
$0(){},
$S:0}
A.hx9.prototype={
$0(){return this.a.$1(this.b.a)},
$S:0}
A.hxa.prototype={
$3(d,e,f){var x=this.b,w=this.a
return w.f.$2(d,new A.Jp(x,x.a===w.c,e))},
$S:13}
A.hxb.prototype={
$1(d){var x=this,w=null,v=x.a,u=d===D.PN,t=v.c,s=u?t-1:t+1,r=s>=0&&s<v.d
t=x.b
u=u?t.gdG():t.gdj()
t=x.c&&r?new A.hxc(x.d,s):w
return F.bz(w,!1,new A.hxd(v.r,d,r,s),w,w,!0,w,!0,w,w,!1,new E.ax(d,y.g),!0,B.r,!1,v.Q,w,w,t,w,G.af,!1,w,u,w,w,w,w)},
$S:z+0}
A.hxc.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.hxd.prototype={
$3(d,e,f){var x=this,w=x.c?x.d:null
return x.a.$2(d,new A.LY(x.b,w,e))},
$S:13};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a8,[A.Hb,A.OL,A.Jp,A.LY,A.LZ])
x(C.fV,[A.dcc,A.aJN])
w(A.hx6,C.dX)
w(A.Jq,C.i)
x(C.d6,[A.hx7,A.hxa,A.hxb,A.hxd])
x(C.dZ,[A.hx8,A.hx9,A.hxc])})()
C.cw(b.typeUniverse,JSON.parse('{"Jq":{"i":[],"b":[]}}'))
var y={l:C.M("o<Hb>"),u:C.M("o<b>"),g:C.M("ax<aJN>"),q:C.M("ax<m>"),k:C.M("a0"),e:C.M("z")};(function constants(){var x=a.makeConstList
D.Fu=new A.dcc(2,"stable")
D.a2v=new A.OL(1,1,D.Fu,null)
D.eda=x([],y.l)
D.PN=new A.aJN(0,"previous")
D.aiw=new A.aJN(1,"next")
D.b4I=new A.dcc(0,"compact")})()};
(a=>{a["nQQ0e6e3TJQyn4cA1va2hHpzZyU="]=a.current})($__dart_deferred_initializers__);