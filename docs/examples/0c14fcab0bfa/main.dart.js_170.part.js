((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
pJu(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.d2([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
qC8(d,e,f){var x
A:{if(D.cp===d||D.oy===d){x=e-f
break A}if(D.uf===d){x=e-0.5857864376269049*f
break A}if(D.a3k===d||D.a3l===d){x=e
break A}if(D.ajv===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
oYm(d,e){var x,w=B.mV(d,e,0.3333333333333333)
w.toString
x=B.mV(d,e,0.6666666666666666)
x.toString
return new B.d2([d,w,x,e])},
pFy(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.d2([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
pGX(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.pFy(new A.nEk(),new A.nEl(),2)
case 5:return A.pFy(new A.nEm(),new A.nEn(),2)
case 1:return D.edx
case 2:return B.a([A.oYm(C.k6,C.dm)],y.e)
case 3:return B.a([A.oYm(C.k6,G.zG),A.oYm(G.zG,C.dm)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cE(x)))
v=new A.nEo()
u=B.a([C.k6],y.g)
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
x.push(new B.d2([s,o,n,p]))}return x}},
qJ4(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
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
C.d.kW(f,w)
C.d.a8p(f,w,B.a([new B.d2([p,new B.q(r,l),new B.q(i,h),g]),new B.d2([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
qGE(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ev(8,D.f7b,!1,y.S)
for(x=y.e,w=J.cA(d),v=0;v<6;++v){u=D.Z8[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.qJ4(A.pGX(u,e,f))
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
r.push(new B.d2([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
nJ7(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.Z8[x]===d?1:0)
return w},
oYl(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cA(d),w=J.cA(e),v=0;v<x.gag(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
ai7(d){var x,w,v
for(x=J.cA(d),w=0,v=1;v<x.gag(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.Z8[w]},
eYG(d){var x,w,v,u=A.ai7(d).a
for(x=J.cA(d),w=0;w<x.gag(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
up(d,e,f,g,h){var x=null
return new A.mO(h,x,d,f,e?D.b8j:D.Gp,x,x,x,0,g)},
Z9(d){var x,w,v,u=null
A:{if(d instanceof A.mO){x=d
break A}if(d instanceof B.cl){w=d.a
v=d.b
x=A.up(v,!1,u,w,D.cp)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.up(v,!1,u,w,D.oy)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.up(v,!1,u,w,D.uf)
break A}if(d instanceof B.m0){w=d.a
x=A.up(C.bv,!0,u,w,D.cp)
break A}x=u
break A}return x},
poT(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.oYl(d.gal5(),e.gal5(),f)
if(d.gaCw()||e.gaCw()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.oYl(d.aJE(v),e.aJE(v),f))
u=C.d.cB(w,new A.hEP())
t=B.fS(d.a,e.a,f)
s=A.ai7(x)
r=A.ai7(w[0])
q=A.ai7(w[1])
p=A.ai7(w[2])
o=A.ai7(w[3])
n=B.rD(d.d,e.d,f)
n.toString
m=A.pJu(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bs(l,e.e,f)
else l=f<0.5?l:e.e
k=A.eYG(x)
if(u)w=null
j=B.qa(d.x,e.x,f)
i=B.bs(d.y,e.y,f)
i.toString
return new A.mO(s,new A.dgI(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fS(d.a,e.a,f)
t=A.ai7(x)
s=B.rD(d.d,e.d,f)
s.toString
r=A.pJu(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bs(q,e.e,f)
else q=f<0.5?q:e.e
p=A.eYG(x)
o=B.qa(d.x,e.x,f)
n=B.bs(d.y,e.y,f)
n.toString
return new A.mO(t,null,s,q,r,p,null,o,n,w)},
qfK(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bu(d[x],e[x]))return!1
return!0},
Pw:function Pw(d,e){this.a=d
this.b=e},
nEk:function nEk(){},
nEl:function nEl(){},
nEm:function nEm(){},
nEn:function nEn(){},
nEo:function nEo(){},
dgI:function dgI(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hEY:function hEY(){},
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
hEU:function hEU(){},
hEP:function hEP(){},
hET:function hET(){},
hEQ:function hEQ(d,e){this.a=d
this.b=e},
hES:function hES(d,e,f){this.a=d
this.b=e
this.c=f},
hER:function hER(d,e){this.a=d
this.b=e},
hEO:function hEO(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hEV:function hEV(){},
mw:function mw(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hEW:function hEW(d){this.a=d},
hEX:function hEX(){},
eh1:function eh1(){},
eh2:function eh2(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[317],A)
D=c[872]
E=c[591]
G=c[819]
H=c[349]
F=c[413]
A.Pw.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.dgI.prototype={
gaFq(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.d.cB(this.gaFq(),new A.hEY())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.dgI&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aO(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
mz(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.ao(s,", ")+")"},
N(d){return this.mz()}}
A.mO.prototype={
gyQ(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gal5(){var x=this.r
return x==null?A.nJ7(this.b):x},
gaCw(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
aJE(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaFq()[d]
if(w!=null)return A.nJ7(w)
return this.gal5()},
gaij(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cp){w=x.c
w=w==null?null:C.d.cB(w.gaFq(),new A.hEU())
w=w!==!1}return w},
aOJ(d,e){var x=this,w=x.x
return new A.mO(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.J:w).G(0,d),Math.max(x.y,e),x.a)},
rA(d){return this.aOJ(d,0)},
gf6(){var x=this.a.ghY()
return new B.L(x,x,x,x)},
W(d){var x,w=this,v=w.a.W(d),u=w.d.bj(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bj(0,d)
return new A.mO(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
amD(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.Gp
return new A.mO(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bl(d){var x=null
return this.amD(x,x,x,d,x)},
jI(d){var x=null
return this.amD(d,x,x,x,x)},
aLH(d,e){return this.amD(d,e,null,null,null)},
kk(d,e){var x=A.Z9(d)
if(x!=null)return A.poT(x,this,e)
return this.uV(d,e)},
kv(d,e){var x=A.Z9(d)
if(x!=null)return A.poT(this,x,e)
return this.uW(d,e)},
blj(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a5(a4),a1=d.x,a2=a1==null?null:a1.a5(a4)
if(a2==null)a2=C.J
x=a3.az(-a5)
w=new A.hET()
v=new A.hER(new A.hEQ(d,w),new A.hES(d,Math.max(x.gaF()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.C
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaCw()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aJE(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ev(4,d.gal5(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].us(0,C.au)
o=g[1].us(0,C.au)
f=g[2].us(0,C.au)
e=B.qe(x,g[3].us(0,C.au),f,a1,o).H2()
return new B.bC(x,B.a([new B.ao(e.e,e.f),new B.ao(e.r,e.w),new B.ao(e.x,e.y),new B.ao(e.z,e.Q)],y.K),m)},
a41(d,e,f){var x=this.blj(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qe(x.a,w[3],t,v,u)},
cIy(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.q(a0,a1),new B.q(a2,a1),new B.q(a2,a3),new B.q(a0,a3)],y.g)
a3=$.B()
a0=B.a([],y.v)
x=new B.ac(a3.r,C.O,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.hEO(a4,u,s,r)
p=q.$1(C.k6)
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
else n=a2&&A.eYG(o)==null?A.ai7(o):d
if(n==null){o.toString
m=A.qGE(o,s,r)}else m=A.pGX(n,s,r)
l=n===D.uf||n===D.a3k||n===D.a3l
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
t=new B.oP(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bO(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.L(new B.dg())
return x},
DF(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gaij()){x=new B.ac($.B().r,C.O,null,null,B.a([],y.v))
x.L(new B.fk(p.a41(d,e,f)))
return x}x=$.pXx()
B.lO(p)
w=x.a.get(p)
if(w==null){w=B.au(y.z,y.i)
x.a_(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bC(new B.D(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gag(w)>=8)w.bM(0)
q=p.blj(new B.w(0,0,0+v,0+t),e,f)
r=p.cIy(q.a,q.b,q.c)
w.a_(0,s,r)}return r.bN(new B.q(x,u))},
cQ(d,e){return this.DF(d,e,0)},
iC(d){return this.cQ(d,null)},
hz(d,e){return this.DF(d,e,this.a.ghY())},
mC(d){return this.hz(d,null)},
gqI(){return!0},
mQ(d,e,f,g){if(this.gaij())d.bZ(this.a41(e,g,0),f)
else d.ab(this.DF(e,g,0),f)},
wR(d,e,f){return this.mQ(d,e,f,null)},
fS(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b9)return
x=t.b
if(x===0){if(u.gaij())d.bZ(u.a41(e,f,0),t.lh())
else d.ab(u.DF(e,f,0),t.lh())
return}if(u.gaij()){x=u.a41(e,f,-t.gxd())
w=u.a41(e,f,t.ghY())
$.B()
v=B.G()
v.r=t.a.gt()
d.vb(x,w,v)
return}d.ab(u.DF(e,f,-(x*t.d)/2),t.lh())},
K(d,e){return this.fS(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.mO&&e.a.j(0,x.a)&&e.b===x.b&&J.I(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bu(e.r,x.r)&&A.qfK(e.w,x.w)&&J.I(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dd(v)
x=w.w
if(x==null)x=null
else x=B.dd(new B.rH(x,new A.hEV(),B.aP(x).m("rH<1,a8?>")))
return B.aO(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gyQ())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.ao(t,", ")}t=u.c
v=t==null||t.gb2(0)?"":" "+t.mz()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.mw.prototype={
fT(d){var x,w=this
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
buJ(d,e){var x,w,v,u=this,t=null,s=d===E.bo
if(s||d===E.bq)x=C.bv
else{x=u.fT(d)
x=B.fJ(new B.ao(x,x))}w=s?D.b8j:D.Gp
v=s?u.r:t
return new A.mO(u.a,t,x,v,w,u.w,t,t,0,e)},
E1(d){return this.buJ(d,C.q)},
aKz(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bq
x=d.b
if(x==null)x=E.bq
w=d.c
if(w==null)w=E.bq
v=d.d
if(v==null)v=E.bq
if(i===x&&x===w&&w===v)return k.buJ(i,e)
u=new A.hEW(k)
t=new A.hEX()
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
return new A.mO(k.a,j,new H.iV(r,q,p,u),l,new B.d2([o,n,m,t]),k.w,j,j,0,e)},
qv(d){return this.aKz(d,C.q)},
u8(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.mw(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
M8(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.mw(v,u,t,s,r,q,x.r,w)},
bvV(d){var x=null
return this.M8(x,d,x,x,x,x)},
aLA(d){var x=null
return this.M8(x,x,x,x,d,x)},
bw1(d){var x=null
return this.M8(x,x,x,d,x,x)},
bvZ(d){var x=null
return this.M8(x,x,d,x,x,x)},
bvU(d){var x=null
return this.M8(d,x,x,x,x,x)},
bw7(d){var x=null
return this.M8(x,x,x,x,x,d)},
amE(d,e,f,g,h){return this.M8(d,e,f,g,h,null)},
a6U(d,e,f,g){return this.M8(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.mw&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bu(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.dd(w)
return B.aO(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.eh1.prototype={}
A.eh2.prototype={}
var z=a.updateTypes(["y(Pw?)","ao(mW)","p(mW)"])
A.nEk.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:229}
A.nEl.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:229}
A.nEm.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:229}
A.nEn.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:229}
A.nEo.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cA(e*d)/e},
$S:14}
A.hEY.prototype={
$1(d){return d==null},
$S:z+0}
A.hEU.prototype={
$1(d){return d==null||d===D.cp},
$S:z+0}
A.hEP.prototype={
$1(d){return A.eYG(d)==null},
$S:1867}
A.hET.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cA(d),w=0,v=0;v<6;++v){u=D.Z8[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.qC8(u,e,f)}return w},
$S:815}
A.hEQ.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:815}
A.hES.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eR(this.c.$3(d,x,e)),0))},
$S:1869}
A.hER.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ao(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.a5C(w,new B.ao(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1870}
A.hEO.prototype={
$1(d){var x=this,w=x.b
return x.a[w].ar(0,D.emr[w].bj(0,d.a*x.c)).ar(0,D.e6H[w].bj(0,d.b*x.d))},
$S:321}
A.hEV.prototype={
$1(d){return d},
$S:469}
A.hEW.prototype={
$1(d){var x
if(d===E.bq||d===E.bo)x=C.au
else{x=this.a.fT(d)
x=new B.ao(x,x)}return x},
$S:z+1}
A.hEX.prototype={
$1(d){return d===E.bo?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Pw,B.fV)
v(B.d5,[A.nEk,A.nEl,A.nEm,A.nEn,A.hEY,A.hEU,A.hEP,A.hET,A.hEQ,A.hER,A.hEO,A.hEV,A.hEW,A.hEX])
v(B.dR,[A.nEo,A.hES])
v(B.a8,[A.eh2,A.eh1])
w(A.dgI,A.eh2)
w(A.mO,B.di)
w(A.mw,A.eh1)
x(A.eh1,B.bD)
x(A.eh2,B.bD)})()
B.cv(b.typeUniverse,JSON.parse('{"mO":{"di":[],"f5":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("r2"),b:x("o<V<p>>"),g:x("o<q>"),v:x("o<eN>"),K:x("o<ao>"),U:x("o<mW>"),e:x("o<+(q,q,q,q)>"),s:x("o<m>"),n:x("o<p>"),m:x("o<Pw?>"),H:x("V<p>"),i:x("iA"),z:x("+(D,nB?,p)"),S:x("+(q,q,q,q)"),Q:x("qW")}})();(function constants(){var x=a.makeConstList
D.uf=new A.Pw(2,"bevel")
D.cp=new A.Pw(0,"round")
D.Gp=new B.d2([0,0,0,0])
D.e6H=x([C.k6,C.dm,F.Kt,F.qS],y.g)
D.oy=new A.Pw(1,"continuous")
D.a3k=new A.Pw(3,"notch")
D.a3l=new A.Pw(4,"step")
D.ajv=new A.Pw(5,"concave")
D.Z8=x([D.cp,D.oy,D.uf,D.a3k,D.a3l,D.ajv],B.M("o<Pw>"))
D.eGL=new B.q(0.72,0)
D.eHk=new B.q(0.44,0)
D.b0I=new B.q(0.22,0.22)
D.f6Z=new B.d2([C.k6,D.eGL,D.eHk,D.b0I])
D.eFC=new B.q(0,0.44)
D.eG3=new B.q(0,0.72)
D.f7_=new B.d2([D.b0I,D.eFC,D.eG3,C.dm])
D.edx=x([D.f6Z,D.f7_],y.e)
D.emr=x([C.dm,F.Kt,F.qS,C.k6],y.g)
D.vT=new A.mw(D.cp,4,8,12,16,28,null,null)
D.b8j=new B.d2([1,1,1,1])
D.f7b=new B.d2([C.E,C.E,C.E,C.E])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"r6p","pXx",()=>B.pQ("RawCornerBorder paths"))})()};
(a=>{a["8rUDZ8WcdhaE+ZIouu6mwwaMfVQ="]=a.current})($__dart_deferred_initializers__);