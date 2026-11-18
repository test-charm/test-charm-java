package org.testcharm.jfactory.test;

import org.testcharm.jfactory.Spec;
import org.testcharm.jfactory.test.entity.AmazonConfig;
import org.testcharm.jfactory.test.entity.Customer;
import org.testcharm.jfactory.test.entity.Order;
import org.testcharm.jfactory.test.entity.OrderLine;
import org.testcharm.jfactory.test.entity.ReceiveInfo;
import org.testcharm.jfactory.test.entity.Sku;
import org.testcharm.jfactory.test.entity.SkuMapping;
import org.testcharm.jfactory.test.entity.TrackingPackage;
import org.testcharm.jfactory.test.entity.TrackingPackageLine;
import org.testcharm.jfactory.test.entity.Warehouse;
import org.testcharm.jfactory.test.entity.WarehouseProvider;

public class Specs {
    public static class AMAZON_CONFIG extends Spec<AmazonConfig> {
        @Override
        public void main() {
            property("customer").is(CUSTOMER.class);
        }
    }

    public static class CUSTOMER extends Spec<Customer> {
        @Override
        public void main() {
            property("amazonConfig").reverseAssociation("customer");
            property("skus").reverseAssociation("customer");
        }
    }

    public static class ORDER extends Spec<Order> {
        @Override
        public void main() {
            property("customer").is(CUSTOMER.class);

            property("lines").reverseAssociation("order");
            property("trackingPackages").reverseAssociation("order");
            property("receiveInfo").reverseAssociation("order");
        }
    }

    public static class ORDER_LINE extends Spec<OrderLine> {
        @Override
        public void main() {
            property("order").is(ORDER.class);
            property("sku").is(SKU.class);
        }
    }

    public static class RECEIVE_INFO extends Spec<ReceiveInfo> {
        @Override
        public void main() {
            property("order").is(ORDER.class);
        }
    }

    public static class SKU extends Spec<Sku> {
        @Override
        public void main() {
            property("customer").is(CUSTOMER.class);

            property("skuMappings").reverseAssociation("sku");
        }
    }

    public static class SKU_MAPPING extends Spec<SkuMapping> {
        @Override
        public void main() {
            property("sku").is(SKU.class);
        }
    }

    public static class TRACKING_PACKAGE extends Spec<TrackingPackage> {
        @Override
        public void main() {
            property("order").is(ORDER.class);
            property("warehouse").is(WAREHOUSE.class);

            property("packageLines").reverseAssociation("trackingPackage");
        }
    }

    public static class TRACKING_PACKAGE_LINE extends Spec<TrackingPackageLine> {
        @Override
        public void main() {
            property("trackingPackage").is(TRACKING_PACKAGE.class);
            property("sku").is(SKU.class);
        }
    }

    public static class WAREHOUSE extends Spec<Warehouse> {
        @Override
        public void main() {
            property("provider").is(WAREHOUSE_PROVIDER.class);
        }
    }

    public static class WAREHOUSE_PROVIDER extends Spec<WarehouseProvider> {
        @Override
        public void main() {
            property("warehouses").reverseAssociation("provider");
        }
    }
}
