import {Body,Controller,Delete,Get,Param,Patch,Post,UseGuards} from "@nestjs/common";import {PrismaService} from "./prisma.service";import {JwtGuard} from "./auth/jwt.guard";
const models={users:"user",suppliers:"supplier","purchase-requests":"purchaseRequest",rfqs:"rfq",quotations:"quotation","purchase-orders":"purchaseOrder",deliveries:"delivery",inspections:"inspection",invoices:"invoice",documents:"document","audit-events":"auditEvent"} as const;
@Controller()@UseGuards(JwtGuard)export class ResourcesController{constructor(private db:PrismaService){}private model(name:string){const k=models[name as keyof typeof models];if(!k)throw new Error("Unknown resource");return (this.db as any)[k]}
@Get(":resource")list(@Param("resource")r:string){return this.model(r).findMany({take:200,orderBy:{createdAt:"desc"}})}
@Get(":resource/:id")one(@Param("resource")r:string,@Param("id")id:string){return this.model(r).findUnique({where:{id}})}
@Post(":resource")create(@Param("resource")r:string,@Body()data:Record<string,unknown>){if(r==="audit-events")throw new Error("Audit events are indexer-managed");return this.model(r).create({data})}
@Patch(":resource/:id")update(@Param("resource")r:string,@Param("id")id:string,@Body()data:Record<string,unknown>){return this.model(r).update({where:{id},data})}
@Delete(":resource/:id")remove(@Param("resource")r:string,@Param("id")id:string){return this.model(r).delete({where:{id}})}}
