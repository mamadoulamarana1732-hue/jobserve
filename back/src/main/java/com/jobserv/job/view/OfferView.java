package com.jobserv.job.view;

public class OfferView {
    public interface Id {}
    public interface Title {}
    public interface Rating {}
    public interface Probability {}
    public interface IsSpeculative {}
    public interface HasConnection {}
    public interface HasCorrectDiplomaLevel {}
    public interface GotJobInterview {}
    public interface LastUpdatedAt {}
    public interface Company {}
    public interface Application {}

    public interface OfferViewList extends Id, Title, Rating, Probability, LastUpdatedAt, Company, CompanyView.CompanyViewList, Application, ApplicationView.ApplicationViewList {}
    public interface OfferViewDetail extends OfferViewList, IsSpeculative,
            HasConnection, HasCorrectDiplomaLevel, GotJobInterview,
            LastUpdatedAt, Company, CompanyView.CompanyViewList,
            Application, ApplicationView.ApplicationViewList {}
}
