((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,F,A={
l3i(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dE([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
lJ2(d,e,f){var x
A:{if(D.bG===d||D.mG===d){x=e-f
break A}if(D.qg===d){x=e-0.5857864376269049*f
break A}if(D.a5X===d||D.a5Y===d){x=e
break A}if(D.a5Z===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
kBq(d,e){var x,w=B.lW(d,e,0.3333333333333333)
w.toString
x=B.lW(d,e,0.6666666666666666)
x.toString
return new B.dE([d,w,x,e])},
l0M(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.dE([v,new B.r(s+t*m,u+w*m),new B.r(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
kAP(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.l0M(new A.jFx(),new A.jFy(),2)
case 5:return A.l0M(new A.jFz(),new A.jFA(),2)
case 1:return D.ds7
case 2:return B.a([A.kBq(C.jW,C.dl)],y.e)
case 3:return B.a([A.kBq(C.jW,G.wA),A.kBq(G.wA,C.dl)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.d9(x)))
v=new A.jFB()
u=B.a([C.jW],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.r(v.$2(1-(t-1)/x,e),r))
u.push(new B.r(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.lW(s,p,0.3333333333333333)
o.toString
n=B.lW(s,p,0.6666666666666666)
n.toString
x.push(new B.dE([s,o,n,p]))}return x}},
lOL(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aQ(d,y.S)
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
g=new B.r((i+t)/2,(h+s)/2)
C.e.lp(f,w)
C.e.XY(f,w,B.a([new B.dE([p,new B.r(r,l),new B.r(i,h),g]),new B.dE([g,new B.r(t,s),new B.r(k,j),m])],x))}return f},
l3A(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.el(8,D.e4U,!1,y.S)
for(x=y.e,w=J.cy(d),v=0;v<6;++v){u=D.P3[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.lOL(A.kAP(u,e,f))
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
r.push(new B.dE([new B.r(o.a+m.a*t,o.b+m.b*t),new B.r(l.a+k.a*t,l.b+k.b*t),new B.r(j.a+i.a*t,j.b+i.b*t),new B.r(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
jIY(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.P3[x]===d?1:0)
return w},
kBp(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cy(d),w=J.cy(e),v=0;v<x.gah(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
a13(d){var x,w,v
for(x=J.cy(d),w=0,v=1;v<x.gah(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.P3[w]},
dz0(d){var x,w,v,u=A.a13(d).a
for(x=J.cy(d),w=0;w<x.gah(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
pj(d,e,f,g,h){var x=null
return new A.kh(h,x,d,f,e?D.aOx:D.zs,x,x,x,0,g)},
Jd(d){var x,w,v,u=null
A:{if(d instanceof A.kh){x=d
break A}if(d instanceof B.c_){w=d.a
v=d.b
x=A.pj(v,!1,u,w,D.bG)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.pj(v,!1,u,w,D.mG)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.pj(v,!1,u,w,D.qg)
break A}if(d instanceof B.jv){w=d.a
x=A.pj(C.bh,!0,u,w,D.bG)
break A}x=u
break A}return x},
kTh(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.kBp(d.ga6m(),e.ga6m(),f)
if(d.gakH()||e.gakH()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.kBp(d.aq1(v),e.aq1(v),f))
u=C.e.cN(w,new A.eJw())
t=B.ez(d.a,e.a,f)
s=A.a13(x)
r=A.a13(w[0])
q=A.a13(w[1])
p=A.a13(w[2])
o=A.a13(w[3])
n=B.nQ(d.d,e.d,f)
n.toString
m=A.l3i(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.b7(l,e.e,f)
else l=f<0.5?l:e.e
k=A.dz0(x)
if(u)w=null
j=B.mO(d.x,e.x,f)
i=B.b7(d.y,e.y,f)
i.toString
return new A.kh(s,new A.ciu(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.ez(d.a,e.a,f)
t=A.a13(x)
s=B.nQ(d.d,e.d,f)
s.toString
r=A.l3i(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.b7(q,e.e,f)
else q=f<0.5?q:e.e
p=A.dz0(x)
o=B.mO(d.x,e.x,f)
n=B.b7(d.y,e.y,f)
n.toString
return new A.kh(t,null,s,q,r,p,null,o,n,w)},
ltV(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bM(d[x],e[x]))return!1
return!0},
Gt:function Gt(d,e){this.a=d
this.b=e},
jFx:function jFx(){},
jFy:function jFy(){},
jFz:function jFz(){},
jFA:function jFA(){},
jFB:function jFB(){},
ciu:function ciu(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eJF:function eJF(){},
kh:function kh(d,e,f,g,h,i,j,k,l,m){var _=this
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
eJB:function eJB(){},
eJw:function eJw(){},
eJA:function eJA(){},
eJx:function eJx(d,e){this.a=d
this.b=e},
eJz:function eJz(d,e,f){this.a=d
this.b=e
this.c=f},
eJy:function eJy(d,e){this.a=d
this.b=e},
eJv:function eJv(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eJC:function eJC(){},
js:function js(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
eJD:function eJD(d){this.a=d},
eJE:function eJE(){},
d4g:function d4g(){},
d4h:function d4h(){}},D,G,E
J=c[1]
B=c[0]
C=c[2]
H=c[327]
F=c[339]
A=a.updateHolder(c[302],A)
D=c[636]
G=c[813]
E=c[333]
A.Gt.prototype={
a8(){return"RawCornerStyle."+this.b}}
A.ciu.prototype={
gamY(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb0(d){return C.e.cN(this.gamY(),new A.eJF())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ciu&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga3(d){var x=this
return B.aE(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kJ(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.B("topStart",t.a),new B.B("topEnd",t.b),new B.B("bottomStart",t.c),new B.B("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.e.aW(s,", ")+")"},
I(d){return this.kJ()}}
A.kh.prototype={
gxK(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
ga6m(){var x=this.r
return x==null?A.jIY(this.b):x},
gakH(){if(this.w==null){var x=this.c
x=x==null?null:x.gb0(0)
x=x===!1}else x=!0
return x},
aq1(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gamY()[d]
if(w!=null)return A.jIY(w)
return this.ga6m()},
ga4j(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.bG){w=x.c
w=w==null?null:C.e.cN(w.gamY(),new A.eJB())
w=w!==!1}return w},
auK(d,e){var x=this,w=x.x
return new A.kh(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.E:w).C(0,d),Math.max(x.y,e),x.a)},
pk(d){return this.auK(d,0)},
geA(){var x=this.a.gh6()
return new B.L(x,x,x,x)},
ac(d){var x,w=this,v=w.a.ac(d),u=w.d.bm(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bm(0,d)
return new A.kh(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
a7J(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.zs
return new A.kh(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
aT(d){var x=null
return this.a7J(x,x,x,d,x)},
ij(d){var x=null
return this.a7J(d,x,x,x,x)},
as_(d,e){return this.a7J(d,e,null,null,null)},
iO(d,e){var x=A.Jd(d)
if(x!=null)return A.kTh(x,this,e)
return this.q0(d,e)},
iS(d,e){var x=A.Jd(d)
if(x!=null)return A.kTh(this,x,e)
return this.q1(d,e)},
aTv(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.Y(a4),a1=d.x,a2=a1==null?null:a1.Y(a4)
if(a2==null)a2=C.E
x=a3.aU(-a5)
w=new A.eJA()
v=new A.eJy(new A.eJx(d,w),new A.eJz(d,Math.max(x.gbu()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.I
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gakH()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aq1(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.el(4,d.ga6m(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].pB(0,C.ai)
o=g[1].pB(0,C.ai)
f=g[2].pB(0,C.ai)
e=B.pi(x,g[3].pB(0,C.ai),f,a1,o).DZ()
return new B.bz(x,B.a([new B.az(e.e,e.f),new B.az(e.r,e.w),new B.az(e.x,e.y),new B.az(e.z,e.Q)],y.K),m)},
Uh(d,e,f){var x=this.aTv(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.pi(x.a,w[3],t,v,u)},
bXX(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.r(e,d),new B.r(a0,d),new B.r(a0,a1),new B.r(e,a1)],y.g)
a1=$.H()
e=B.a([],y.v)
x=new B.al(a1.r,C.S,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.eJv(a2,v,s,r)
p=q.$1(C.jW)
u=p.a
t=p.b
if(v===0){u=new B.bJ(u,t)
e.push(u)
t=x.f
if(t!=null)u.bI(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.av(u,t)
e.push(u)
t=x.f
if(t!=null)u.bI(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.kAP(a1,s,r):A.l3A(w,s,r)
else{n=a5[v]
o=A.dz0(n)==null?A.kAP(A.a13(n),s,r):A.l3A(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.J)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.qO(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bI(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.P(new B.dK())
return x},
xg(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga4j()){x=new B.al($.H().r,C.S,null,null,B.a([],y.v))
x.P(new B.f6(p.Uh(d,e,f)))
return x}x=$.ldm()
B.mP(p)
w=x.a.get(p)
if(w==null){w=B.ar(y.z,y.i)
x.Z(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bz(new B.y(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gah(w)>=8)w.bS(0)
q=p.aTv(new B.F(0,0,0+v,0+t),e,f)
r=p.bXX(q.a,q.b,q.c)
w.Z(0,s,r)}return r.cj(new B.r(x,u))},
c6(d,e){return this.xg(d,e,0)},
hd(d){return this.c6(d,null)},
fl(d,e){return this.xg(d,e,this.a.gh6())},
l4(d){return this.fl(d,null)},
gne(){return!0},
l1(d,e,f,g){if(this.ga4j())d.cE(this.Uh(e,g,0),f)
else d.ai(this.xg(e,g,0),f)},
rQ(d,e,f){return this.l1(d,e,f,null)},
f0(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.aM)return
x=t.b
if(x===0){if(u.ga4j())d.cE(u.Uh(e,f,0),t.jR())
else d.ai(u.xg(e,f,0),t.jR())
return}if(u.ga4j()){x=u.Uh(e,f,-t.gt4())
w=u.Uh(e,f,t.gh6())
$.H()
v=B.I()
v.r=t.a.gt()
d.vm(x,w,v)
return}d.ai(u.xg(e,f,-(x*t.d)/2),t.jR())},
T(d,e){return this.f0(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.kh&&e.a.i(0,x.a)&&e.b===x.b&&J.z(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bM(e.r,x.r)&&A.ltV(e.w,x.w)&&J.z(e.x,x.x)&&e.y===x.y},
ga3(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.cC(v)
x=w.w
if(x==null)x=null
else x=B.cC(new B.nU(x,new A.eJC(),B.aI(x).k("nU<1,a0?>")))
return B.aE(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gxK())x="full"
else{w=u.d
x=t.length===0?w.I(0):w.I(0)+", full at "+C.e.aW(t,", ")}t=u.c
v=t==null||t.gb0(0)?"":" "+t.kJ()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.I(0)+")"}}
A.js.prototype={
hv(d){var x,w=this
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
b_d(d,e){var x,w,v,u=this,t=null,s=d===E.b2
if(s||d===E.aN)x=C.bh
else{x=u.hv(d)
x=B.eT(new B.az(x,x))}w=s?D.aOx:D.zs
v=s?u.r:t
return new A.kh(u.a,t,x,v,w,u.w,t,t,0,e)},
CB(d){return this.b_d(d,C.o)},
aqO(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.aN
x=d.b
if(x==null)x=E.aN
w=d.c
if(w==null)w=E.aN
v=d.d
if(v==null)v=E.aN
if(i===x&&x===w&&w===v)return k.b_d(i,e)
u=new A.eJD(k)
t=new A.eJE()
s=C.e.l(B.a([i,x,w,v],y.U),E.b2)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.kh(k.a,j,new H.hT(r,q,p,u),l,new B.dE([o,n,m,t]),k.w,j,j,0,e)},
no(d){return this.aqO(d,C.o)},
pr(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.js(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
FQ(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.js(v,u,t,s,r,q,x.r,w)},
b0e(d){var x=null
return this.FQ(x,d,x,x,x,x)},
b0p(d){var x=null
return this.FQ(x,x,x,x,d,x)},
b0k(d){var x=null
return this.FQ(x,x,x,d,x,x)},
b0i(d){var x=null
return this.FQ(x,x,d,x,x,x)},
b0d(d){var x=null
return this.FQ(d,x,x,x,x,x)},
b0r(d){var x=null
return this.FQ(x,x,x,x,x,d)},
a7M(d,e,f,g,h){return this.FQ(d,e,f,g,h,null)},
WD(d,e,f,g){return this.FQ(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.js&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bM(e.w,w.w)
else x=!0
return x},
ga3(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cC(w)
return B.aE(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.d4g.prototype={}
A.d4h.prototype={}
var z=a.updateTypes(["A(Gt?)","az(jL)","q(jL)"])
A.jFx.prototype={
$1(d){return new B.r(1-Math.sin(d),1-Math.cos(d))},
$S:233}
A.jFy.prototype={
$1(d){return new B.r(-Math.cos(d),Math.sin(d))},
$S:233}
A.jFz.prototype={
$1(d){return new B.r(Math.cos(d),Math.sin(d))},
$S:233}
A.jFA.prototype={
$1(d){return new B.r(-Math.sin(d),Math.cos(d))},
$S:233}
A.jFB.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cC(e*d)/e},
$S:11}
A.eJF.prototype={
$1(d){return d==null},
$S:z+0}
A.eJB.prototype={
$1(d){return d==null||d===D.bG},
$S:z+0}
A.eJw.prototype={
$1(d){return A.dz0(d)==null},
$S:1455}
A.eJA.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cy(d),w=0,v=0;v<6;++v){u=D.P3[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.lJ2(u,e,f)}return w},
$S:663}
A.eJx.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:663}
A.eJz.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eM(this.c.$3(d,x,e)),0))},
$S:1457}
A.eJy.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.az(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.L(g,0,1)
if(g===0)return w
x=this.b
x=B.amN(w,new B.az(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1458}
A.eJv.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aO(0,D.dxJ[w].bm(0,d.a*x.c)).aO(0,D.dnd[w].bm(0,d.b*x.d))},
$S:260}
A.eJC.prototype={
$1(d){return d},
$S:586}
A.eJD.prototype={
$1(d){var x
if(d===E.aN||d===E.b2)x=C.ai
else{x=this.a.hv(d)
x=new B.az(x,x)}return x},
$S:z+1}
A.eJE.prototype={
$1(d){return d===E.b2?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Gt,B.fa)
v(B.cS,[A.jFx,A.jFy,A.jFz,A.jFA,A.eJF,A.eJB,A.eJw,A.eJA,A.eJx,A.eJy,A.eJv,A.eJC,A.eJD,A.eJE])
v(B.dH,[A.jFB,A.eJz])
v(B.a0,[A.d4h,A.d4g])
w(A.ciu,A.d4h)
w(A.kh,B.ct)
w(A.js,A.d4g)
x(A.d4g,B.bl)
x(A.d4h,B.bl)})()
B.ck(b.typeUniverse,JSON.parse('{"kh":{"ct":[],"e8":[]}}'))
var y=(function rtii(){var x=B.K
return{_:x("nC"),b:x("p<V<q>>"),g:x("p<r>"),v:x("p<e6>"),K:x("p<az>"),U:x("p<jL>"),e:x("p<+(r,r,r,r)>"),s:x("p<n>"),n:x("p<q>"),m:x("p<Gt?>"),H:x("V<q>"),i:x("jc"),z:x("+(y,l8?,q)"),S:x("+(r,r,r,r)"),Q:x("pm")}})();(function constants(){var x=a.makeConstList
D.qg=new A.Gt(2,"bevel")
D.bG=new A.Gt(0,"round")
D.zs=new B.dE([0,0,0,0])
D.dnd=x([C.jW,C.dl,F.Ht,F.mD],y.g)
D.mG=new A.Gt(1,"continuous")
D.a5X=new A.Gt(3,"notch")
D.a5Y=new A.Gt(4,"step")
D.a5Z=new A.Gt(5,"concave")
D.P3=x([D.bG,D.mG,D.qg,D.a5X,D.a5Y,D.a5Z],B.K("p<Gt>"))
D.dQ1=new B.r(0.72,0)
D.dQq=new B.r(0.44,0)
D.aIM=new B.r(0.22,0.22)
D.e4O=new B.dE([C.jW,D.dQ1,D.dQq,D.aIM])
D.dPd=new B.r(0,0.44)
D.dPv=new B.r(0,0.72)
D.e4P=new B.dE([D.aIM,D.dPd,D.dPv,C.dl])
D.ds7=x([D.e4O,D.e4P],y.e)
D.dxJ=x([C.dl,F.Ht,F.mD,C.jW],y.g)
D.qf=new A.js(D.bG,4,8,12,16,28,null,null)
D.aOx=new B.dE([1,1,1,1])
D.e4U=new B.dE([C.M,C.M,C.M,C.M])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"m9l","ldm",()=>B.qg("RawCornerBorder paths"))})()};
(a=>{a["PGwsiM0a+b9kZlTsR5Efcu3rGgw="]=a.current})($__dart_deferred_initializers__);