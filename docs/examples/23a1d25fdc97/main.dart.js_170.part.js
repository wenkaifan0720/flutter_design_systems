((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
pKP(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.cZ([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
qDw(d,e,f){var x
A:{if(D.cq===d||D.oz===d){x=e-f
break A}if(D.uj===d){x=e-0.5857864376269049*f
break A}if(D.a3p===d||D.a3q===d){x=e
break A}if(D.ajE===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
oZw(d,e){var x,w=B.mV(d,e,0.3333333333333333)
w.toString
x=B.mV(d,e,0.6666666666666666)
x.toString
return new B.cZ([d,w,x,e])},
pGT(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.cZ([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
pIh(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.pGT(new A.nFo(),new A.nFp(),2)
case 5:return A.pGT(new A.nFq(),new A.nFr(),2)
case 1:return D.edM
case 2:return B.a([A.oZw(C.k7,C.dp)],y.e)
case 3:return B.a([A.oZw(C.k7,G.zH),A.oZw(G.zH,C.dp)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cE(x)))
v=new A.nFs()
u=B.a([C.k7],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.q(v.$2(1-(t-1)/x,e),r))
u.push(new B.q(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mV(s,p,0.3333333333333333)
o.toString
n=B.mV(s,p,0.6666666666666666)
n.toString
x.push(new B.cZ([s,o,n,p]))}return x}},
qKs(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.q((i+t)/2,(h+s)/2)
C.d.kX(f,w)
C.d.a8v(f,w,B.a([new B.cZ([p,new B.q(r,l),new B.q(i,h),g]),new B.cZ([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
qI1(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ev(8,D.f7p,!1,y.S)
for(x=y.e,w=J.cz(d),v=0;v<6;++v){u=D.Zb[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.qKs(A.pIh(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.cZ([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
nKb(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.Zb[x]===d?1:0)
return w},
oZv(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cz(d),w=J.cz(e),v=0;v<x.gag(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
aio(d){var x,w,v
for(x=J.cz(d),w=0,v=1;v<x.gag(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.Zb[w]},
eZ5(d){var x,w,v,u=A.aio(d).a
for(x=J.cz(d),w=0;w<x.gag(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
uq(d,e,f,g,h){var x=null
return new A.mO(h,x,d,f,e?D.b8t:D.Gs,x,x,x,0,g)},
Ze(d){var x,w,v,u=null
A:{if(d instanceof A.mO){x=d
break A}if(d instanceof B.cm){w=d.a
v=d.b
x=A.uq(v,!1,u,w,D.cq)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.uq(v,!1,u,w,D.oz)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.uq(v,!1,u,w,D.uj)
break A}if(d instanceof B.m0){w=d.a
x=A.uq(C.bv,!0,u,w,D.cq)
break A}x=u
break A}return x},
pq8(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.oZv(d.gala(),e.gala(),f)
if(d.gaCH()||e.gaCH()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.oZv(d.aJR(v),e.aJR(v),f))
u=C.d.cB(w,new A.hFs())
t=B.fR(d.a,e.a,f)
s=A.aio(x)
r=A.aio(w[0])
q=A.aio(w[1])
p=A.aio(w[2])
o=A.aio(w[3])
n=B.rE(d.d,e.d,f)
n.toString
m=A.pKP(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bs(l,e.e,f)
else l=f<0.5?l:e.e
k=A.eZ5(x)
if(u)w=null
j=B.q9(d.x,e.x,f)
i=B.bs(d.y,e.y,f)
i.toString
return new A.mO(s,new A.dh_(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fR(d.a,e.a,f)
t=A.aio(x)
s=B.rE(d.d,e.d,f)
s.toString
r=A.pKP(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bs(q,e.e,f)
else q=f<0.5?q:e.e
p=A.eZ5(x)
o=B.q9(d.x,e.x,f)
n=B.bs(d.y,e.y,f)
n.toString
return new A.mO(t,null,s,q,r,p,null,o,n,w)},
qh6(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bu(d[x],e[x]))return!1
return!0},
PA:function PA(d,e){this.a=d
this.b=e},
nFo:function nFo(){},
nFp:function nFp(){},
nFq:function nFq(){},
nFr:function nFr(){},
nFs:function nFs(){},
dh_:function dh_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hFB:function hFB(){},
mO:function mO(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
hFx:function hFx(){},
hFs:function hFs(){},
hFw:function hFw(){},
hFt:function hFt(d,e){this.a=d
this.b=e},
hFv:function hFv(d,e,f){this.a=d
this.b=e
this.c=f},
hFu:function hFu(d,e){this.a=d
this.b=e},
hFr:function hFr(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hFy:function hFy(){},
mv:function mv(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hFz:function hFz(d){this.a=d},
hFA:function hFA(){},
ehn:function ehn(){},
eho:function eho(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[317],A)
D=c[872]
E=c[591]
G=c[819]
H=c[349]
F=c[413]
A.PA.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.dh_.prototype={
gaFC(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.d.cB(this.gaFC(),new A.hFB())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.dh_&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aO(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
mD(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.ap(s,", ")+")"},
O(d){return this.mD()}}
A.mO.prototype={
gyS(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gala(){var x=this.r
return x==null?A.nKb(this.b):x},
gaCH(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
aJR(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaFC()[d]
if(w!=null)return A.nKb(w)
return this.gala()},
gair(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cq){w=x.c
w=w==null?null:C.d.cB(w.gaFC(),new A.hFx())
w=w!==!1}return w},
aOW(d,e){var x=this,w=x.x
return new A.mO(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.J:w).G(0,d),Math.max(x.y,e),x.a)},
rD(d){return this.aOW(d,0)},
gfd(){var x=this.a.ghZ()
return new B.L(x,x,x,x)},
W(d){var x,w=this,v=w.a.W(d),u=w.d.bj(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bj(0,d)
return new A.mO(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
amI(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.Gs
return new A.mO(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bm(d){var x=null
return this.amI(x,x,x,d,x)},
jK(d){var x=null
return this.amI(d,x,x,x,x)},
aLU(d,e){return this.amI(d,e,null,null,null)},
kl(d,e){var x=A.Ze(d)
if(x!=null)return A.pq8(x,this,e)
return this.uX(d,e)},
kw(d,e){var x=A.Ze(d)
if(x!=null)return A.pq8(this,x,e)
return this.uY(d,e)},
blx(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a6(a4),a1=d.x,a2=a1==null?null:a1.a6(a4)
if(a2==null)a2=C.J
x=a3.az(-a5)
w=new A.hFw()
v=new A.hFu(new A.hFt(d,w),new A.hFv(d,Math.max(x.gaF()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.C
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaCH()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aJR(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ev(4,d.gala(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].uu(0,C.au)
o=g[1].uu(0,C.au)
f=g[2].uu(0,C.au)
e=B.qd(x,g[3].uu(0,C.au),f,a1,o).H4()
return new B.bC(x,B.a([new B.ao(e.e,e.f),new B.ao(e.r,e.w),new B.ao(e.x,e.y),new B.ao(e.z,e.Q)],y.K),m)},
a46(d,e,f){var x=this.blx(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qd(x.a,w[3],t,v,u)},
cJ0(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.q(a0,a1),new B.q(a2,a1),new B.q(a2,a3),new B.q(a0,a3)],y.g)
a3=$.B()
a0=B.a([],y.v)
x=new B.ac(a3.r,C.O,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.hFr(a4,u,s,r)
p=q.$1(C.k7)
a3=p.a
t=p.b
if(u===0){a3=new B.bn(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bO(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.as(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bO(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.eZ5(o)==null?A.aio(o):d
if(n==null){o.toString
m=A.qI1(o,s,r)}else m=A.pIh(n,s,r)
l=n===D.uj||n===D.a3p||n===D.a3q
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.A)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.as(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bO(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.oQ(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bO(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.L(new B.dh())
return x},
DG(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gair()){x=new B.ac($.B().r,C.O,null,null,B.a([],y.v))
x.L(new B.fi(p.a46(d,e,f)))
return x}x=$.pYV()
B.lN(p)
w=x.a.get(p)
if(w==null){w=B.au(y.z,y.i)
x.a_(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bC(new B.D(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gag(w)>=8)w.bM(0)
q=p.blx(new B.w(0,0,0+v,0+t),e,f)
r=p.cJ0(q.a,q.b,q.c)
w.a_(0,s,r)}return r.bN(new B.q(x,u))},
cR(d,e){return this.DG(d,e,0)},
iD(d){return this.cR(d,null)},
hQ(d,e){return this.DG(d,e,this.a.ghZ())},
mZ(d){return this.hQ(d,null)},
gqJ(){return!0},
mU(d,e,f,g){if(this.gair())d.c_(this.a46(e,g,0),f)
else d.ab(this.DG(e,g,0),f)},
wS(d,e,f){return this.mU(d,e,f,null)},
fY(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b9)return
x=t.b
if(x===0){if(u.gair())d.c_(u.a46(e,f,0),t.li())
else d.ab(u.DG(e,f,0),t.li())
return}if(u.gair()){x=u.a46(e,f,-t.gxe())
w=u.a46(e,f,t.ghZ())
$.B()
v=B.G()
v.r=t.a.gt()
d.vd(x,w,v)
return}d.ab(u.DG(e,f,-(x*t.d)/2),t.li())},
K(d,e){return this.fY(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.mO&&e.a.j(0,x.a)&&e.b===x.b&&J.I(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bu(e.r,x.r)&&A.qh6(e.w,x.w)&&J.I(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.de(v)
x=w.w
if(x==null)x=null
else x=B.de(new B.rJ(x,new A.hFy(),B.aP(x).m("rJ<1,a8?>")))
return B.aO(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
O(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gyS())x="full"
else{w=u.d
x=t.length===0?w.O(0):w.O(0)+", full at "+C.d.ap(t,", ")}t=u.c
v=t==null||t.gb2(0)?"":" "+t.mD()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.O(0)+")"}}
A.mv.prototype={
fU(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
buZ(d,e){var x,w,v,u=this,t=null,s=d===E.bo
if(s||d===E.bq)x=C.bv
else{x=u.fU(d)
x=B.fI(new B.ao(x,x))}w=s?D.b8t:D.Gs
v=s?u.r:t
return new A.mO(u.a,t,x,v,w,u.w,t,t,0,e)},
E2(d){return this.buZ(d,C.q)},
aKM(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bq
x=d.b
if(x==null)x=E.bq
w=d.c
if(w==null)w=E.bq
v=d.d
if(v==null)v=E.bq
if(i===x&&x===w&&w===v)return k.buZ(i,e)
u=new A.hFz(k)
t=new A.hFA()
s=C.d.k(B.a([i,x,w,v],y.U),E.bo)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.mO(k.a,j,new H.iV(r,q,p,u),l,new B.cZ([o,n,m,t]),k.w,j,j,0,e)},
qw(d){return this.aKM(d,C.q)},
ua(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.mv(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
Mc(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.mv(v,u,t,s,r,q,x.r,w)},
bw9(d){var x=null
return this.Mc(x,d,x,x,x,x)},
aLN(d){var x=null
return this.Mc(x,x,x,x,d,x)},
bwg(d){var x=null
return this.Mc(x,x,x,d,x,x)},
bwd(d){var x=null
return this.Mc(x,x,d,x,x,x)},
bw8(d){var x=null
return this.Mc(d,x,x,x,x,x)},
bwm(d){var x=null
return this.Mc(x,x,x,x,x,d)},
amJ(d,e,f,g,h){return this.Mc(d,e,f,g,h,null)},
a7_(d,e,f,g){return this.Mc(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.mv&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bu(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.de(w)
return B.aO(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.ehn.prototype={}
A.eho.prototype={}
var z=a.updateTypes(["x(PA?)","ao(mW)","p(mW)"])
A.nFo.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:239}
A.nFp.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:239}
A.nFq.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:239}
A.nFr.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:239}
A.nFs.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cA(e*d)/e},
$S:15}
A.hFB.prototype={
$1(d){return d==null},
$S:z+0}
A.hFx.prototype={
$1(d){return d==null||d===D.cq},
$S:z+0}
A.hFs.prototype={
$1(d){return A.eZ5(d)==null},
$S:1873}
A.hFw.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cz(d),w=0,v=0;v<6;++v){u=D.Zb[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.qDw(u,e,f)}return w},
$S:638}
A.hFt.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:638}
A.hFv.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eS(this.c.$3(d,x,e)),0))},
$S:1875}
A.hFu.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ao(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.a5M(w,new B.ao(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1876}
A.hFr.prototype={
$1(d){var x=this,w=x.b
return x.a[w].av(0,D.emG[w].bj(0,d.a*x.c)).av(0,D.e6W[w].bj(0,d.b*x.d))},
$S:304}
A.hFy.prototype={
$1(d){return d},
$S:446}
A.hFz.prototype={
$1(d){var x
if(d===E.bq||d===E.bo)x=C.au
else{x=this.a.fU(d)
x=new B.ao(x,x)}return x},
$S:z+1}
A.hFA.prototype={
$1(d){return d===E.bo?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.PA,B.fU)
v(B.d5,[A.nFo,A.nFp,A.nFq,A.nFr,A.hFB,A.hFx,A.hFs,A.hFw,A.hFt,A.hFu,A.hFr,A.hFy,A.hFz,A.hFA])
v(B.dR,[A.nFs,A.hFv])
v(B.a8,[A.eho,A.ehn])
w(A.dh_,A.eho)
w(A.mO,B.dj)
w(A.mv,A.ehn)
x(A.ehn,B.bE)
x(A.eho,B.bE)})()
B.cv(b.typeUniverse,JSON.parse('{"mO":{"dj":[],"fg":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("r3"),b:x("o<V<p>>"),g:x("o<q>"),v:x("o<eN>"),K:x("o<ao>"),U:x("o<mW>"),e:x("o<+(q,q,q,q)>"),s:x("o<m>"),n:x("o<p>"),m:x("o<PA?>"),H:x("V<p>"),i:x("iz"),z:x("+(D,nf?,p)"),S:x("+(q,q,q,q)"),Q:x("qW")}})();(function constants(){var x=a.makeConstList
D.uj=new A.PA(2,"bevel")
D.cq=new A.PA(0,"round")
D.Gs=new B.cZ([0,0,0,0])
D.e6W=x([C.k7,C.dp,F.Kv,F.qT],y.g)
D.oz=new A.PA(1,"continuous")
D.a3p=new A.PA(3,"notch")
D.a3q=new A.PA(4,"step")
D.ajE=new A.PA(5,"concave")
D.Zb=x([D.cq,D.oz,D.uj,D.a3p,D.a3q,D.ajE],B.M("o<PA>"))
D.eGY=new B.q(0.72,0)
D.eHx=new B.q(0.44,0)
D.b0S=new B.q(0.22,0.22)
D.f7c=new B.cZ([C.k7,D.eGY,D.eHx,D.b0S])
D.eFP=new B.q(0,0.44)
D.eGg=new B.q(0,0.72)
D.f7d=new B.cZ([D.b0S,D.eFP,D.eGg,C.dp])
D.edM=x([D.f7c,D.f7d],y.e)
D.emG=x([C.dp,F.Kv,F.qT,C.k7],y.g)
D.vV=new A.mv(D.cq,4,8,12,16,28,null,null)
D.b8t=new B.cZ([1,1,1,1])
D.f7p=new B.cZ([C.E,C.E,C.E,C.E])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"r7N","pYV",()=>B.pQ("RawCornerBorder paths"))})()};
(a=>{a["ePAg1wzDYqXC/4IgycYI5dPzPK4="]=a.current})($__dart_deferred_initializers__);